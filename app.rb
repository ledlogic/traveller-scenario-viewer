# Traveller Scenario Viewer — Sinatra version
# Run: bundle exec ruby app.rb
# Gemfile: sinatra ~> 3.0, kramdown ~> 2.4, kramdown-parser-gfm ~> 1.1

require 'sinatra'
require 'kramdown'
require 'json'
require 'fileutils'
require 'tmpdir'
require 'time'
require 'erb'

begin
  require 'zip'
  HAVE_RUBYZIP = true
rescue LoadError
  HAVE_RUBYZIP = false
end

SCENARIOS_DIR = File.join(__dir__, 'scenarios')

# ── PDF reference library ──────────────────────────────────────
# Points at a local folder of rulebook PDFs (not shipped in this repo —
# these are your own purchased/owned files). Checked in order; first
# one that actually exists on this machine wins. Override with the
# TRAVELLER_PDF_DIR environment variable if none of these fit — e.g.
#   TRAVELLER_PDF_DIR="/some/other/path" bundle exec ruby app.rb
PDF_DIR_CANDIDATES = [
  ENV['TRAVELLER_PDF_DIR'],
  'G:/My Drive/Games/M-Z/Traveller/Traveller Mongoose',
  'G:\\My Drive\\Games\\M-Z\\Traveller\\Traveller Mongoose',
  '/mnt/g/My Drive/Games/M-Z/Traveller/Traveller Mongoose',    # WSL-mounted G:
  File.expand_path('~/Google Drive/Games/M-Z/Traveller/Traveller Mongoose')
].compact

def pdf_reference_dir
  PDF_DIR_CANDIDATES.find { |d| Dir.exist?(d) }
end


set :public_folder, File.join(__dir__, 'public')
set :port, ENV.fetch('PORT', 8090).to_i   # Heroku supplies PORT
set :bind, ENV.fetch('BIND', ENV['PORT'] ? '0.0.0.0' : 'localhost')

# ── Upload watcher ──────────────────────────────────────────────
# Drop a "traveller-viewer (N).zip" export into ./uploads and this
# class + background thread picks it up within a few seconds, unzips
# the docs/ folder for each scenario it finds inside, and syncs those
# files into scenarios/<slug>/docs. Once extraction and sync succeed,
# the zip is deleted automatically -- nothing accumulates in uploads/.
#
# This used to live in a separate bin/watch_uploads.rb file, required
# in from here. It's now inlined directly below so app.rb is a single
# self-contained file with no other Ruby files to keep track of.
class UploadWatcher
  DEFAULT_PATTERN = /\Atraveller[- ](?:scenario[- ])?viewer.*\.zip\z/i.freeze

  attr_reader :uploads_dir, :scenarios_dir, :pattern, :mirror, :keep, :dry_run, :log

  def initialize(project_dir: Dir.pwd, uploads_dir: nil, scenarios_dir: nil,
                 pattern: DEFAULT_PATTERN, mirror: false, keep: false, dry_run: false,
                 log: $stdout)
    @project_dir   = File.expand_path(project_dir)
    @uploads_dir   = File.expand_path(uploads_dir || File.join(@project_dir, 'uploads'))
    @scenarios_dir = File.expand_path(scenarios_dir || File.join(@project_dir, 'scenarios'))
    @pattern       = pattern
    @mirror        = mirror
    @keep          = keep
    @dry_run       = dry_run
    @log           = log

    FileUtils.mkdir_p(@uploads_dir)
  end

  # Runs one polling pass: finds matching zips, processes each, returns
  # the number processed. Safe to call repeatedly in a loop.
  def run_once!
    candidates = Dir.children(uploads_dir)
                     .select { |f| f.match?(pattern) }
                     .map { |f| File.join(uploads_dir, f) }
                     .select { |f| File.file?(f) }
                     .sort_by { |f| File.mtime(f) }

    processed = 0
    candidates.each do |zip_path|
      next unless stable?(zip_path) # skip files still being written/downloaded

      say "found #{File.basename(zip_path)}"
      process_zip(zip_path)
      processed += 1
    end
    processed
  end

  # Blocking loop -- polls forever until interrupted (Ctrl-C). Only
  # useful if you run this class standalone instead of via the Thread
  # started automatically below.
  def run_forever!(interval: 5)
    say "watching #{uploads_dir} every #{interval}s (pattern: #{pattern.inspect})"
    say "scenarios root: #{scenarios_dir}"
    say "mode: #{dry_run ? 'DRY RUN' : 'live'}"
    loop do
      run_once!
      sleep interval
    end
  rescue Interrupt
    say 'stopped'
  end

  private

  # A file is "stable" if its size hasn't changed across a short window --
  # this avoids grabbing a zip mid-download/mid-copy.
  def stable?(path, wait: 0.4)
    size1 = File.size(path)
    sleep wait
    size2 = File.size(path)
    size1 == size2 && size1 > 0
  rescue Errno::ENOENT
    false # file vanished between listing and checking -- skip it this pass
  end

  def process_zip(zip_path)
    Dir.mktmpdir('travviewer-') do |tmp|
      extract(zip_path, tmp)

      docs_dirs = Dir.glob(File.join(tmp, '**', 'scenarios', '*', 'docs'))
      if docs_dirs.empty?
        say '  no scenarios/*/docs found inside this zip -- skipping, leaving file in place for inspection'
        return
      end

      docs_dirs.each do |src_docs|
        slug        = File.basename(File.dirname(src_docs))
        src_root    = File.dirname(src_docs)
        dest_root   = File.join(scenarios_dir, slug)
        dest_docs   = File.join(dest_root, 'docs')

        # Copy meta.json if present in the zip's scenario root
        src_meta  = File.join(src_root, 'meta.json')
        dest_meta = File.join(dest_root, 'meta.json')
        if File.exist?(src_meta)
          FileUtils.mkdir_p(dest_root) unless dry_run
          FileUtils.cp(src_meta, dest_meta) unless dry_run
          say "  [#{slug}] meta.json copied"
        end

        sync_docs(src_docs, dest_docs, slug)
        prune_unlisted_docs(dest_docs, dest_meta, slug)
        sync_img(File.join(src_root, 'img'), File.join(dest_root, 'img'), slug)
      end

      archive_or_delete(zip_path)
    end
  end

  def extract(zip_path, dest_dir)
    if HAVE_RUBYZIP
      Zip::File.open(zip_path) do |zip|
        zip.each do |entry|
          out = File.join(dest_dir, entry.name)
          FileUtils.mkdir_p(File.dirname(out))
          entry.extract(out) unless File.exist?(out)
        end
      end
    else
      system('unzip', '-oq', zip_path, '-d', dest_dir, exception: true)
    end
  end

  # Copy new or changed files from the zip's scenario img/ folder. Never deletes
  # existing images (they are often large and added by hand).
  def sync_img(src_img, dest_img, slug)
    return unless Dir.exist?(src_img)

    FileUtils.mkdir_p(dest_img) unless dry_run
    added, updated, unchanged = [], [], []

    Dir.glob(File.join(src_img, '*')).each do |src_file|
      next unless File.file?(src_file)
      name      = File.basename(src_file)
      dest_file = File.join(dest_img, name)

      if !File.exist?(dest_file)
        added << name
        FileUtils.cp(src_file, dest_file) unless dry_run
      elsif !FileUtils.identical?(src_file, dest_file)
        updated << name
        FileUtils.cp(src_file, dest_file) unless dry_run
      else
        unchanged << name
      end
    end

    say "  [#{slug}] img: #{added.size} added, #{updated.size} updated, #{unchanged.size} unchanged"
    (added + updated).each { |name| say "    - img/#{name}" }
  end

  def sync_docs(src_docs, dest_docs, slug)
    FileUtils.mkdir_p(dest_docs) unless dry_run

    src_files  = Dir.glob(File.join(src_docs, '*')).map { |f| File.basename(f) }
    dest_files = Dir.exist?(dest_docs) ? Dir.glob(File.join(dest_docs, '*')).map { |f| File.basename(f) } : []

    added, updated, unchanged = [], [], []

    src_files.each do |name|
      src_file  = File.join(src_docs, name)
      dest_file = File.join(dest_docs, name)

      if !File.exist?(dest_file)
        added << name
        FileUtils.cp(src_file, dest_file) unless dry_run
      elsif !FileUtils.identical?(src_file, dest_file)
        updated << name
        FileUtils.cp(src_file, dest_file) unless dry_run
      else
        unchanged << name
      end
    end

    removed = mirror ? (dest_files - src_files) : []
    removed.each { |name| FileUtils.rm(File.join(dest_docs, name)) unless dry_run } if mirror

    say "  [#{slug}] #{added.size} added, #{updated.size} updated, #{unchanged.size} unchanged" \
        "#{mirror ? ", #{removed.size} removed (mirror mode)" : ''}"
    (added + updated).each { |name| say "    - #{name}" }
    removed.each { |name| say "    - removed: #{name}" }
  end

  def archive_or_delete(zip_path)
    return if dry_run

    if keep
      say "  leaving #{File.basename(zip_path)} in place (--keep)"
      return
    end

    FileUtils.rm(zip_path)
    say "  deleted #{File.basename(zip_path)} after successful sync"
  end

  def say(msg)
    log.puts("[#{Time.now.strftime('%H:%M:%S')}] #{msg}")
  end
end

# Starts once when the app boots, polls in the background for the life
# of the process. A failed pass (bad zip, permissions, whatever) is
# logged and skipped rather than crashing the whole server.
Thread.new do
  watcher = UploadWatcher.new(project_dir: __dir__)
  loop do
    begin
      watcher.run_once!
    rescue => e
      warn "upload watcher error: #{e.message}"
    end
    sleep 5
  end
end

# ── Scenario discovery ──────────────────────────────────────────
def load_scenarios
  scenarios = {}
  return scenarios unless Dir.exist?(SCENARIOS_DIR)

  Dir.entries(SCENARIOS_DIR).sort.each do |slug|
    dir       = File.join(SCENARIOS_DIR, slug)
    meta_file = File.join(dir, 'meta.json')
    docs_dir  = File.join(dir, 'docs')
    img_dir   = File.join(dir, 'img')
    next unless File.directory?(dir) && slug !~ /^\./
    next unless File.exist?(meta_file) && File.directory?(docs_dir)

    begin
      meta = JSON.parse(File.read(meta_file, encoding: 'utf-8'))
      meta['slug']    = slug
      meta['dir']     = dir
      meta['docs_dir'] = docs_dir
      meta['img_dir']  = img_dir
      scenarios[slug] = meta
    rescue => e
      warn "Could not parse meta.json for #{slug}: #{e.message}"
    end
  end
  scenarios
end

# ── Render shell ────────────────────────────────────────────────
# Colour the two rival companies and their mainframes: blue for Heliarch and
# ARBITER, red for Kovalenko-Straub and COUNTERSIGN. Only text nodes are
# touched, never tags, attributes or code blocks.
NAME_COLOURS = [
  [/\b(Heliarch Dynamics|Heliarch|ARBITER)\b/,                         'name-blue'],
  [/\b(Kovalenko-Straub Robotics|Kovalenko-Straub|K-S|COUNTERSIGN)\b/, 'name-red'],
].freeze

def colorize_names(html)
  html.split(%r{(<pre.*?</pre>|<code.*?</code>|<[^>]+>)}m).each_with_index.map do |part, i|
    next part if i.odd?
    NAME_COLOURS.reduce(part) { |s, (re, cls)| s.gsub(re) { "<span class=\"#{cls}\">#{$1}</span>" } }
  end.join
end

def render_shell(opts = {})
  accent   = opts[:accent_color] || '#c8a96e'
  nav_html = opts[:nav_html] || ''
  prev_href = opts[:prev_href]
  next_href = opts[:next_href]
  scenario_slug = opts[:scenario_slug]
  search_query  = opts[:search_query] || ''

  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>#{opts[:title]}</title>
    <link rel="stylesheet" href="/style.css">
    <style>:root { --accent: #{accent}; }</style>
    </head>
    <body>
    <div class="app">
      <header class="topbar no-print">
        <div class="topbar-left">
          <a class="topbar-home" href="/" title="All scenarios">⌂</a>
          <button id="sidebar-toggle" title="Toggle sidebar">☰</button>
          <span class="topbar-sep">·</span>
          <span class="topbar-title">#{opts[:scenario_title]}</span>
          #{opts[:scenario_subtitle] ? "<span class=\"topbar-sub\">#{opts[:scenario_subtitle]}</span>" : ''}
        </div>
        <div class="topbar-right">
          #{opts[:reader_href] ? "<a class=\"topbar-refs\" href=\"#{opts[:reader_href]}\" title=\"Plain reading mode, no sidebar\">Reader</a>" : ''}
          #{opts[:characters_href] ? "<a class=\"topbar-refs\" href=\"#{opts[:characters_href]}\" title=\"One character at a time, ready to print\">Characters</a>" : ''}
          <a class="topbar-refs" href="/references" title="Rulebook PDF reference library">References</a>
          <button id="refresh-btn" title="Auto-refresh: click to cycle Off, 15 sec, 1 min, 5 min">⟳ Off</button>
          <button id="print-btn">⎙ Print</button>
          <button id="theme-toggle">☾</button>
        </div>
      </header>
      <div class="layout">
        <nav class="sidebar no-print" id="sidebar">
          <form class="sidebar-search no-print" action="/s/#{scenario_slug}/search" method="get">
            <input type="search" name="q" placeholder="Search this scenario…" value="#{Rack::Utils.escape_html(search_query)}" aria-label="Search this scenario">
          </form>
          <div class="sidebar-inner">#{nav_html}</div>
        </nav>
        <main class="content" id="content">
          <div class="print-header print-only">
            <div class="print-scenario">#{opts[:scenario_title]}</div>
            <div class="print-doc">#{opts[:print_title] || opts[:title]}</div>
          </div>
          <style>:root { --print-scenario-title: #{opts[:scenario_title].to_s.gsub('"','\"').inspect}; }</style>
          <article class="document">
            #{opts[:content_html]}
          </article>
          <div class="doc-nav no-print">
            #{prev_href ? "<a class=\"doc-nav-btn\" href=\"#{prev_href}\">← Previous</a>" : '<span></span>'}
            #{next_href ? "<a class=\"doc-nav-btn\" href=\"#{next_href}\">Next →</a>" : '<span></span>'}
          </div>
        </main>
      </div>
    </div>
    <script src="/app.js"></script>
    </body>
    </html>
  HTML
end

# ── Routes ──────────────────────────────────────────────────────
get '/references/pdf/*' do
  dir = pdf_reference_dir
  halt 404, 'No reference directory configured' unless dir

  rel_parts = params[:splat].first.to_s.split('/')
  halt 400, 'Bad path' if rel_parts.any? { |p| p == '..' || p.empty? }

  full_path = File.expand_path(File.join(dir, *rel_parts))
  halt 403, 'Forbidden' unless full_path.start_with?(File.expand_path(dir) + File::SEPARATOR)
  halt 404, 'Not found' unless File.file?(full_path) && full_path.downcase.end_with?('.pdf')

  send_file full_path, type: 'application/pdf', disposition: 'inline'
end

get '/references' do
  dir = pdf_reference_dir
  pdfs = dir ? Dir.glob(File.join(dir, '**', '*.pdf')).sort : []

  rows = pdfs.map do |path|
    rel_fs   = path.sub(/\A#{Regexp.escape(dir)}[\/\\]/, '')
    rel_web  = rel_fs.split(/[\/\\]/).map { |p| ERB::Util.url_encode(p) }.join('/')
    href     = "/references/pdf/#{rel_web}"
    <<~ROW
      <li class="ref-row">
        <a href="#{href}" target="_blank" rel="noopener">📄 #{Rack::Utils.escape_html(File.basename(path, '.pdf'))}</a>
        <span class="ref-path">#{Rack::Utils.escape_html(rel_fs)}</span>
      </li>
    ROW
  end.join

  body_html = if dir.nil?
    checked = PDF_DIR_CANDIDATES.map { |d| "<code>#{Rack::Utils.escape_html(d)}</code>" }.join('<br>')
    <<~HTML
      <div class="ref-card">
        <p>No PDF reference folder found on this machine. Checked, in order:</p>
        <p>#{checked}</p>
        <p>If your rulebooks live somewhere else, set the <code>TRAVELLER_PDF_DIR</code>
        environment variable before starting the server, e.g.:</p>
        <pre>TRAVELLER_PDF_DIR="/path/to/your/pdfs" bundle exec ruby app.rb</pre>
      </div>
    HTML
  elsif pdfs.empty?
    "<div class=\"ref-card\"><p>Found the folder (<code>#{Rack::Utils.escape_html(dir)}</code>) but no PDFs in it.</p></div>"
  else
    "<div class=\"ref-card\"><p class=\"ref-dir\">Source: <code>#{Rack::Utils.escape_html(dir)}</code></p><ul class=\"ref-list\">#{rows}</ul></div>"
  end

  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reference Library</title>
    <link rel="stylesheet" href="/style.css">
    </head>
    <body class="index-page">
    <div class="index-shell">
      <header class="index-header">
        <div class="index-logo">TRAVELLER</div>
        <h1 class="index-title">Reference Library</h1>
        <p class="index-hint"><a class="ref-lib-btn" href="/">← Back to scenarios</a></p>
      </header>
      <div class="ref-body">#{body_html}</div>
    </div>
    </body>
    </html>
  HTML
end

get '/' do
  scenarios = load_scenarios
  if scenarios.size == 1
    s = scenarios.values.first
    first = (s['docs'] || []).first
    return redirect(first ? "/s/#{s['slug']}/#{first['file']}" : '/')
  end

  cards = scenarios.values.sort_by { |s| s['inception_date'] || '9999-99-99' }.map do |s|
    first = (s['docs'] || []).first
    href  = first ? "/s/#{s['slug']}/#{first['file']}" : "/s/#{s['slug']}"
    acc   = s['color'] || '#c8a96e'
    date  = s['inception_date']
    <<~CARD
      <a class="scenario-card" href="#{href}" style="--card-accent:#{acc}">
        <div class="card-system">#{s['system'] || 'RPG Scenario'}</div>
        <div class="card-title">#{s['title']}</div>
        #{s['subtitle'] ? "<div class=\"card-sub\">#{s['subtitle']}</div>" : ''}
        #{s['setting']  ? "<div class=\"card-setting\">#{s['setting']}</div>"  : ''}
        #{date ? "<div class=\"card-date\">Started #{date}</div>" : ''}
        <div class="card-count">#{(s['docs'] || []).size} documents</div>
      </a>
    CARD
  end.join

  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Scenario Library</title>
    <link rel="stylesheet" href="/style.css">
    </head>
    <body class="index-page">
    <div class="index-shell">
      <header class="index-header">
        <div class="index-logo">TRAVELLER</div>
        <h1 class="index-title">Scenario Library</h1>
        <p class="index-hint">Select a scenario to begin reading<a class="ref-lib-btn" href="/references">Reference Library</a></p>
      </header>
      <div class="scenario-grid">#{cards}</div>
      <footer class="index-footer">
        To add a scenario: create a folder under <code>scenarios/</code>
        with a <code>meta.json</code> and a <code>docs/</code> subfolder.
        <p class="index-legal">The Traveller game in all forms is owned by Mongoose Publishing. Copyright 1977 - 2026 Mongoose Publishing.</p>
      </footer>
    </div>
    <script src="/app.js"></script>
    </body>
    </html>
  HTML
end

get '/s/:slug' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s
  first = (s['docs'] || []).first
  redirect first ? "/s/#{s['slug']}/#{first['file']}" : '/'
end

# ── Search ──────────────────────────────────────────────────────
# Simple line-level, case-insensitive substring search across every
# document in a scenario. Matches are grouped by document, with the
# matching line shown as a snippet and the search term highlighted.
# Must be registered before the generic '/s/:slug/:filename' route
# below, or Sinatra will match "search" itself as a :filename value.
get '/s/:slug/search' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s

  query = (params[:q] || '').strip
  docs  = s['docs'] || []

  nav_html = docs.map do |d|
    "<a href=\"/s/#{s['slug']}/#{d['file']}\" class=\"nav-item\">#{d['label']}</a>"
  end.join("\n")

  results_html =
    if query.empty?
      '<p class="search-hint">Type a search term and press Enter.</p>'
    else
      matches = []
      docs.each do |d|
        filepath = File.join(s['docs_dir'], d['file'])
        next unless File.exist?(filepath)

        raw = File.read(filepath, encoding: 'utf-8')
        raw.each_line do |line|
          next unless line.downcase.include?(query.downcase)

          snippet = line.strip
          snippet = "#{snippet[0, 220]}…" if snippet.length > 220
          matches << { doc: d, snippet: snippet }
        end
      end

      if matches.empty?
        "<p class=\"search-empty\">No results for \u201c#{Rack::Utils.escape_html(query)}\u201d.</p>"
      else
        escaped_query = Regexp.escape(Rack::Utils.escape_html(query))
        grouped = matches.group_by { |m| m[:doc]['file'] }

        sections = docs.filter_map do |d|
          hits = grouped[d['file']]
          next unless hits

          items = hits.map do |m|
            escaped = Rack::Utils.escape_html(m[:snippet])
            highlighted = escaped.gsub(/#{escaped_query}/i) { |match| "<mark>#{match}</mark>" }
            "<li><a href=\"/s/#{s['slug']}/#{d['file']}\">#{highlighted}</a></li>"
          end.join("\n")

          <<~SECTION
            <h3><a href="/s/#{s['slug']}/#{d['file']}">#{d['label']}</a> <span class="search-count">(#{hits.size})</span></h3>
            <ul class="search-results-list">
              #{items}
            </ul>
          SECTION
        end.join("\n")

        count_label = matches.size == 1 ? 'result' : 'results'
        "<p class=\"search-summary\">#{matches.size} #{count_label} for \u201c#{Rack::Utils.escape_html(query)}\u201d</p>\n#{sections}"
      end
    end

  render_shell(
    title:             query.empty? ? "Search — #{s['title']}" : "\u201c#{query}\u201d — #{s['title']}",
    scenario_title:    s['title'],
    scenario_subtitle: s['subtitle'],
    scenario_slug:     s['slug'],
    accent_color:      s['color'] || '#c8a96e',
    nav_html:          nav_html,
    content_html:      results_html,
    search_query:      query,
    print_title:       'Search Results',
  )
end

# ── Characters mode: one character per page, ready to print ────────
# Splits a characters chapter (or an NPC chapter) at its numbered "## 2.2 —"
# style headings and shows one section at a time, with a dropdown to pick
# which. Neural.AI image prompts and the "Last updated" footer are left out.
# Must be registered before the generic '/s/:slug/:filename' route below.
SECTION_NUMBERED_RE = /\A##\s+\d+\.\d+\b/.freeze
SECTION_ANY_RE      = /\A##\s+/.freeze
SECTION_DROP_RE     = [
  /\A\s*\*\*Neural\.AI image prompt:\*\*/i,   # image generation prompts
  /\A\s*\*Last updated:.*\*\s*\z/i,            # doc footer
].freeze

def character_sections(raw)
  lines = raw.lines.reject { |l| SECTION_DROP_RE.any? { |re| l.match?(re) } }
  split_re = lines.any? { |l| l.match?(SECTION_NUMBERED_RE) } ? SECTION_NUMBERED_RE : SECTION_ANY_RE

  sections = []
  lines.each do |l|
    if l.match?(split_re)
      sections << { heading: l.sub(/\A##\s+/, '').strip, lines: [l] }
    elsif sections.any?
      sections.last[:lines] << l
    end
  end

  sections.each do |sec|
    body = sec[:lines].join.rstrip.sub(/(\s*\n-{3,}\s*)+\z/, '') # drop the trailing rule
    sec[:markdown] = "#{body}\n"
    sec[:label] = sec[:heading]
                  .sub(/\A[\d.]+\s*[—–-]\s*/, '')               # "2.2 — "
                  .sub(/\A(?:CHARACTER|NPC)\s+\d+\s*[—–-]\s*/i, '') # "CHARACTER 1 — "
  end
  sections
end

# The characters chapter for the topbar link: the current doc if it is a
# characters or NPC chapter, otherwise the scenario's characters chapter.
def characters_href(s, current_file = nil)
  docs = s['docs'] || []
  file = if current_file && current_file =~ /character|npc/i
           current_file
         else
           docs.map { |d| d['file'] }.find { |f| f =~ /character/i }
         end
  file ? "/s/#{s['slug']}/characters?doc=#{ERB::Util.url_encode(file)}" : nil
end

get '/s/:slug/characters' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s

  docs = s['docs'] || []
  doc  = if params[:doc]
           docs.find { |d| d['file'] == params[:doc] } # only files listed in meta.json
         else
           docs.find { |d| d['file'] =~ /character/i }
         end
  halt 404, 'No characters chapter in this scenario' unless doc

  filepath = File.join(s['docs_dir'], doc['file'])
  halt 404, 'Document not found' unless File.exist?(filepath)

  sections = character_sections(File.read(filepath, encoding: 'utf-8'))
  halt 404, 'No sections found in this chapter' if sections.empty?

  show_all = params[:c] == 'all'
  idx = params[:c].to_s.match?(/\A\d+\z/) ? params[:c].to_i.clamp(0, sections.size - 1) : 0
  esc  = ->(t) { Rack::Utils.escape_html(t.to_s) }
  base = "/s/#{s['slug']}/"
  link = ->(c) { "#{base}characters?doc=#{ERB::Util.url_encode(doc['file'])}&c=#{c}" }
  md   = ->(m) { colorize_names(Kramdown::Document.new(m, input: 'GFM').to_html) }

  shown = show_all ? sections : [sections[idx]]
  body_html = shown.map { |sec| "<section class=\"sheet\">#{md.(sec[:markdown])}</section>" }.join("\n")

  options = sections.each_with_index.map do |sec, i|
    sel = !show_all && i == idx ? ' selected' : ''
    "<option value=\"#{link.(i)}\"#{sel}>#{esc.(sec[:label])}</option>"
  end
  options << "<option value=\"#{link.('all')}\"#{show_all ? ' selected' : ''}>All, one per page</option>"

  prev_link = !show_all && idx > 0                 ? "<a href=\"#{link.(idx - 1)}\">&larr; #{esc.(sections[idx - 1][:label])}</a>" : '<span></span>'
  next_link = !show_all && idx < sections.size - 1 ? "<a href=\"#{link.(idx + 1)}\">#{esc.(sections[idx + 1][:label])} &rarr;</a>" : '<span></span>'
  title = show_all ? doc['label'] : sections[idx][:label]

  content_type 'text/html'
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>#{esc.(title)} - #{esc.(s['title'])}</title>
    <base href="#{base}">
    <style>
      :root { color-scheme: light dark; }
      body { margin: 0; background: #fbfaf7; color: #1d1d1b; font: 17px/1.6 'Optima', "Times New Roman", serif; }
      main { max-width: 46rem; margin: 0 auto; padding: 1.25rem 1.25rem 4rem; }
      nav.cs-bar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: .75rem; font: 15px/1.4 'Optima', system-ui, sans-serif; margin: 1rem 0; }
      nav.cs-bar a { color: #7a5a1e; text-decoration: none; }
      nav.cs-bar a:hover { text-decoration: underline; }
      nav.cs-bar select, nav.cs-bar button { font: inherit; padding: .3rem .5rem; border: 1px solid #c9c4b8; border-radius: 4px; background: transparent; color: inherit; }
      nav.cs-bar button { cursor: pointer; }
      .cs-pick { display: flex; gap: .5rem; align-items: center; }
      h1, h2, h3, h4 { font-family: 'Optima', system-ui, sans-serif; line-height: 1.25; margin-top: 1.6rem; }
      .sheet > h2:first-child { margin-top: .5rem; }
      img { max-width: 40%; height: auto; border-radius: 4px; }
      table { border-collapse: collapse; width: 100%; font: 14px/1.4 'Optima', system-ui, sans-serif; display: block; overflow-x: auto; margin: .8rem 0; }
      th, td { border: 1px solid #c9c4b8; padding: .3rem .55rem; text-align: left; vertical-align: top; }
      blockquote { margin: 1rem 0; padding: .6rem 1rem; border-left: 4px solid #c8a96e; background: #f1ede2; }
      hr { border: 0; border-top: 1px solid #d8d3c6; margin: 1.5rem 0; }
      .name-blue { color: #2f6fd6; }
      .name-red  { color: #c0392b; }
      @media (prefers-color-scheme: dark) {
        body { background: #16171a; color: #e4e2dc; }
        nav.cs-bar a { color: #d9b86a; }
        nav.cs-bar select, nav.cs-bar button, th, td { border-color: #3a3c42; }
        nav.cs-bar select option { background: #16171a; }
        blockquote { background: #1f2024; }
        hr { border-top-color: #34363c; }
        .name-blue { color: #6fa3ff; }
        .name-red  { color: #ff7b6b; }
      }
      @media print {
        :root { color-scheme: light; }
        body { background: #fff; color: #000; font-size: 10.5pt; }
        main { max-width: none; padding: 0; }
        nav.cs-bar { display: none; }
        table { display: table; font-size: 9pt; }
        tr { break-inside: avoid; }
        img { max-width: 32%; }
        blockquote { background: none; }
        .sheet + .sheet { break-before: page; }
        @page { size: letter; margin: 14mm 16mm; }
      }
    </style>
    </head>
    <body>
    <main>
      <nav class="cs-bar">
        <a href="#{base}#{doc['file']}">&larr; Back to viewer</a>
        <span class="cs-pick">
          <select aria-label="Choose a character" onchange="location.href=this.value">#{options.join}</select>
          <button type="button" onclick="window.print()">&#9113; Print</button>
        </span>
      </nav>
      <article>
        #{body_html}
      </article>
      <nav class="cs-bar">#{prev_link}#{next_link}</nav>
    </main>
    <script>
      document.addEventListener('keydown', function (e) {
        if (e.target.tagName === 'SELECT') return;
        if (e.key === '[' && #{!show_all && idx > 0}) location.href = #{link.(idx - 1).to_json};
        if (e.key === ']' && #{!show_all && idx < sections.size - 1}) location.href = #{link.([idx + 1, sections.size - 1].min).to_json};
      });
    </script>
    </body>
    </html>
  HTML
end

get '/s/:slug/img/:filename' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s

  filename = params[:filename]
  halt 400, 'Bad filename' if filename.include?('/') || filename.include?('..')

  content_type = case File.extname(filename).downcase
                 when '.webp' then 'image/webp'
                 when '.png'  then 'image/png'
                 when '.jpg', '.jpeg' then 'image/jpeg'
                 when '.svg'  then 'image/svg+xml'
                 when '.gif'  then 'image/gif'
                 else halt(400, 'Unsupported image type')
                 end

  filepath = File.join(s['img_dir'], filename)
  halt 404, "Image not found: #{filename} (expected in this scenario's img/ folder)" unless File.exist?(filepath)

  send_file filepath, type: content_type, disposition: 'inline'
end

get '/s/:slug/:filename' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s

  filename = params[:filename]
  halt 400, 'Not a markdown file' unless filename.end_with?('.md')

  filepath = File.join(s['docs_dir'], filename)
  halt 404, 'Document not found' unless File.exist?(filepath)

  raw  = File.read(filepath, encoding: 'utf-8')
  html = colorize_names(Kramdown::Document.new(raw, input: 'GFM').to_html)

  docs = s['docs'] || []
  nav_html = docs.map do |d|
    active = d['file'] == filename ? ' active' : ''
    "<a href=\"/s/#{s['slug']}/#{d['file']}\" class=\"nav-item#{active}\">#{d['label']}</a>"
  end.join("\n")

  idx      = docs.index { |d| d['file'] == filename }
  prev_href = idx && idx > 0              ? "/s/#{s['slug']}/#{docs[idx-1]['file']}" : nil
  next_href = idx && idx < docs.size - 1  ? "/s/#{s['slug']}/#{docs[idx+1]['file']}" : nil

  meta  = idx ? docs[idx] : nil
  label = meta ? meta['label'] : filename.sub('.md','').gsub('_',' ')

  render_shell(
    title:             "#{label} — #{s['title']}",
    scenario_title:    s['title'],
    scenario_subtitle: s['subtitle'],
    scenario_slug:     s['slug'],
    accent_color:      s['color'] || '#c8a96e',
    nav_html:          nav_html,
    content_html:      html,
    prev_href:         prev_href,
    next_href:         next_href,
    print_title:       label,
    reader_href:       "/s/#{s['slug']}/#{filename}/reader",
    characters_href:   characters_href(s, filename),
  )
end

# ── Reader mode: one clean article, no sidebar, top bar or inner scroll box ──
get '/s/:slug/:filename/reader' do
  scenarios = load_scenarios
  s = scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s

  filename = params[:filename]
  halt 400, 'Not a markdown file' unless filename.end_with?('.md')

  filepath = File.join(s['docs_dir'], filename)
  halt 404, 'Document not found' unless File.exist?(filepath)

  raw  = File.read(filepath, encoding: 'utf-8')
  html = colorize_names(Kramdown::Document.new(raw, input: 'GFM').to_html)

  docs = s['docs'] || []
  idx  = docs.index { |d| d['file'] == filename }
  prev_doc = idx && idx > 0             ? docs[idx - 1] : nil
  next_doc = idx && idx < docs.size - 1 ? docs[idx + 1] : nil
  label = idx ? docs[idx]['label'] : filename.sub('.md', '').gsub('_', ' ')
  esc = ->(t) { Rack::Utils.escape_html(t.to_s) }
  base = "/s/#{s['slug']}/"

  prev_link = prev_doc ? "<a href=\"#{base}#{prev_doc['file']}/reader\">&larr; #{esc.(prev_doc['label'])}</a>" : '<span></span>'
  next_link = next_doc ? "<a href=\"#{base}#{next_doc['file']}/reader\">#{esc.(next_doc['label'])} &rarr;</a>" : '<span></span>'

  content_type 'text/html'
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>#{esc.(label)} (reader) - #{esc.(s['title'])}</title>
    <base href="#{base}">
    <style>
      :root { color-scheme: light dark; }
      body { margin: 0; background: #fbfaf7; color: #1d1d1b; font: 18px/1.65 'Optima', "Times New Roman", serif; }
      main { max-width: 42rem; margin: 0 auto; padding: 1.5rem 1.25rem 4rem; }
      nav.reader-links { display: flex; justify-content: space-between; gap: 1rem; font: 15px/1.4 'Optima', system-ui, sans-serif; margin: 1rem 0; }
      nav.reader-links a { color: #7a5a1e; text-decoration: none; }
      nav.reader-links a:hover { text-decoration: underline; }
      h1, h2, h3, h4 { font-family: 'Optima', system-ui, sans-serif; line-height: 1.25; margin-top: 2rem; }
      img { max-width: 100%; height: auto; }
      table { border-collapse: collapse; width: 100%; font: 15px/1.45 'Optima', system-ui, sans-serif; display: block; overflow-x: auto; }
      th, td { border: 1px solid #c9c4b8; padding: .35rem .6rem; text-align: left; vertical-align: top; }
      blockquote { margin: 1rem 0; padding: .6rem 1rem; border-left: 4px solid #c8a96e; background: #f1ede2; }
      code { font-size: .9em; }
      .name-blue { color: #2f6fd6; }
      .name-red  { color: #c0392b; }
      hr { border: 0; border-top: 1px solid #d8d3c6; margin: 2rem 0; }
      @media (prefers-color-scheme: dark) {
        body { background: #16171a; color: #e4e2dc; }
        nav.reader-links a { color: #d9b86a; }
        th, td { border-color: #3a3c42; }
        blockquote { background: #1f2024; }
        hr { border-top-color: #34363c; }
        .name-blue { color: #6fa3ff; }
        .name-red  { color: #ff7b6b; }
      }
    </style>
    </head>
    <body>
    <main>
      <nav class="reader-links"><a href="#{base}#{filename}">&larr; Back to viewer</a><a href="/s/#{s['slug']}">All chapters</a></nav>
      <article>
        #{html}
      </article>
      <nav class="reader-links">#{prev_link}#{next_link}</nav>
    </main>
    </body>
    </html>
  HTML
end

# Injected: prune_unlisted_docs — remove .md files in dest_docs not listed in meta.json
# Called from process_zip after sync_docs
class UploadWatcher
  def prune_unlisted_docs(dest_docs, dest_meta, slug)
    return unless File.exist?(dest_meta) && Dir.exist?(dest_docs)
    begin
      meta = JSON.parse(File.read(dest_meta))
    rescue JSON::ParserError => e
      say "  [#{slug}] prune skipped — could not parse meta.json: #{e.message}"
      return
    end
    listed = Array(meta['docs']).map { |d| d['file'] }.compact.to_set
    return if listed.empty?
    on_disk = Dir.glob(File.join(dest_docs, '*.md')).map { |f| File.basename(f) }
    unlisted = on_disk.reject { |name| listed.include?(name) }
    if unlisted.empty?
      say "  [#{slug}] prune: nothing to remove"
    else
      unlisted.each do |name|
        say "  [#{slug}] prune: removing unlisted #{name}"
        FileUtils.rm(File.join(dest_docs, name)) unless dry_run
      end
      say "  [#{slug}] prune: removed #{unlisted.size} unlisted file(s)"
    end
  end
end