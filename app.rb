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
          #{opts[:edit_href] ? "<a class=\"topbar-refs\" href=\"#{opts[:edit_href]}\" title=\"View and edit this document's markdown\">Edit</a>" : ''}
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
    edit_href:         EDIT_ENABLED ? "/s/#{s['slug']}/#{filename}/edit" : nil,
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

# ── Edit mode: view and edit a document's markdown in the browser ──────
# Enabled by default only when running locally. On Heroku (PORT set) it is
# off unless ALLOW_EDIT=1, so a deployed viewer stays read-only.
# Each save keeps the previous version in scenarios/<slug>/.backups/.
# Note: a later zip upload overwrites docs with the zip's copies, so send
# edited files back to wherever the zips are built before the next upload.
EDIT_ENABLED = ENV.key?('ALLOW_EDIT') ? ENV['ALLOW_EDIT'] == '1' : !ENV['PORT']

helpers do
  # Resolves a doc for editing: must be a .md file inside the scenario's docs/.
  def editable_doc(slug, filename)
    halt 403, 'Editing is turned off on this server' unless EDIT_ENABLED
    s = load_scenarios[slug]
    halt 404, 'Scenario not found' unless s
    halt 400, 'Bad filename' if filename.include?('/') || filename.include?('\\') || filename.include?('..')
    halt 400, 'Not a markdown file' unless filename.end_with?('.md')
    path = File.join(s['docs_dir'], filename)
    halt 404, 'Document not found' unless File.exist?(path)
    [s, path]
  end

  def doc_version(path)
    File.mtime(path).to_f.to_s
  end
end

# Raw markdown, as plain text
get '/s/:slug/:filename/raw' do
  s = load_scenarios[params[:slug]]
  halt 404, 'Scenario not found' unless s
  filename = params[:filename]
  halt 400, 'Bad filename' if filename.include?('/') || filename.include?('..') || !filename.end_with?('.md')
  path = File.join(s['docs_dir'], filename)
  halt 404, 'Document not found' unless File.exist?(path)
  content_type 'text/plain', charset: 'utf-8'
  File.read(path, encoding: 'utf-8')
end

# Live preview of unsaved markdown
post '/s/:slug/:filename/preview' do
  editable_doc(params[:slug], params[:filename])
  content_type 'text/html', charset: 'utf-8'
  colorize_names(Kramdown::Document.new(params[:content].to_s, input: 'GFM').to_html)
end

# Save
post '/s/:slug/:filename/save' do
  s, path = editable_doc(params[:slug], params[:filename])
  content_type 'application/json'

  # Refuse if the file changed on disk since the editor loaded it
  # (another tab, or the upload watcher syncing a zip).
  if params[:version].to_s != doc_version(path)
    status 409
    return { ok: false, error: 'This document changed on disk since you opened it. Copy your text, reload the editor, and apply your changes again.' }.to_json
  end

  old  = File.binread(path).force_encoding('utf-8')
  text = params[:content].to_s.gsub("\r\n", "\n")       # browsers send CRLF from textareas
  text = text.gsub("\n", "\r\n") if old.include?("\r\n") # keep the file's own line endings

  backups = File.join(s['dir'], '.backups')
  FileUtils.mkdir_p(backups)
  stamp = Time.now.strftime('%Y%m%d-%H%M%S')
  File.binwrite(File.join(backups, "#{File.basename(path, '.md')}.#{stamp}.md"), old)

  tmp = "#{path}.tmp"
  File.binwrite(tmp, text)
  File.rename(tmp, path)

  { ok: true, version: doc_version(path), saved_at: Time.now.strftime('%H:%M:%S') }.to_json
end

# The editor page: markdown on the left, live preview on the right
get '/s/:slug/:filename/edit' do
  s, path = editable_doc(params[:slug], params[:filename])
  filename = params[:filename]
  raw  = File.read(path, encoding: 'utf-8').gsub("\r\n", "\n")
  esc  = ->(x) { Rack::Utils.escape_html(x.to_s) }
  base = "/s/#{s['slug']}/"
  docs = s['docs'] || []
  meta = docs.find { |d| d['file'] == filename }
  label = meta ? meta['label'] : filename.sub('.md', '').gsub('_', ' ')
  accent = s['color'] || '#c8a96e'

  content_type 'text/html'
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit: #{esc.(label)} - #{esc.(s['title'])}</title>
    <base href="#{base}">
    <style>
      :root { --accent: #{accent}; color-scheme: light; }
      body.dark { color-scheme: dark; }
      * { box-sizing: border-box; }
      html, body { height: 100%; margin: 0; }
      body { display: flex; flex-direction: column; background: #f5f4f0; color: #1a1a1a; font: 14px/1.5 -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, sans-serif; }
      header { display: flex; align-items: center; gap: 10px; padding: 8px 14px; background: #13151a; color: #d8dae0; flex-shrink: 0; }
      header .title { color: var(--accent); font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
      header .file { color: #777; font-size: 12px; }
      header .spacer { flex: 1; }
      header a, header button { font: inherit; font-size: 13px; color: #8a8f9a; background: none; border: 1px solid #2a2d35; border-radius: 4px; height: 28px; padding: 0 12px; text-decoration: none; display: inline-flex; align-items: center; cursor: pointer; }
      header a:hover, header button:hover { color: #e0e2e8; border-color: var(--accent); }
      header button.primary { color: #14161a; background: var(--accent); border-color: var(--accent); font-weight: 600; }
      header button.primary:disabled { opacity: .45; cursor: default; }
      #status { font-size: 12px; color: #8a8f9a; min-width: 9em; text-align: right; }
      #status.dirty { color: #e0a040; }
      #status.error { color: #ff7b6b; }
      main { flex: 1; display: flex; min-height: 0; }
      #src { flex: 1; resize: none; border: 0; border-right: 1px solid #ddd9d0; padding: 16px 18px; margin: 0; font: 13px/1.55 'Fira Code', Consolas, 'Courier New', monospace; background: #fff; color: inherit; outline: none; tab-size: 2; }
      #preview { flex: 1; overflow-y: auto; padding: 24px 32px 60px; background: #fff; font-family: Georgia, 'Times New Roman', serif; }
      #preview h1, #preview h2, #preview h3, #preview h4 { font-family: -apple-system, 'Segoe UI', Helvetica, sans-serif; line-height: 1.25; }
      #preview h2 { border-bottom: 1px solid #ddd9d0; padding-bottom: .2em; }
      #preview img { max-width: 30%; height: auto; }
      #preview table { border-collapse: collapse; font: 13px/1.4 -apple-system, 'Segoe UI', Helvetica, sans-serif; margin: 1em 0; display: block; overflow-x: auto; }
      #preview th, #preview td { border: 1px solid #ddd9d0; padding: 4px 8px; text-align: left; vertical-align: top; }
      #preview blockquote { border-left: 3px solid var(--accent); margin: 1em 0; padding: .5em 1em; background: #f7f4ec; }
      #preview pre { background: #f0ede5; padding: 10px; overflow-x: auto; }
      #preview hr { border: 0; border-top: 1px solid #ddd9d0; }
      .name-blue { color: #2f6fd6; } .name-red { color: #c0392b; }
      body.preview-off #preview { display: none; }
      body.dark { background: #111316; color: #dde1eb; }
      body.dark #src, body.dark #preview { background: #181b21; }
      body.dark #src { border-right-color: #2a2e38; border-bottom-color: #2a2e38; }
      body.dark #preview th, body.dark #preview td, body.dark #preview h2, body.dark #preview hr { border-color: #2a2e38; }
      body.dark #preview blockquote { background: #1b1e24; }
      body.dark #preview pre { background: #1f232b; }
      body.dark .name-blue { color: #6fa3ff; } body.dark .name-red { color: #ff7b6b; }
      @media (max-width: 800px) { main { flex-direction: column; } #src { border-right: 0; border-bottom: 1px solid #ddd9d0; } }
    </style>
    </head>
    <body>
    <header>
      <span class="title">#{esc.(label)}</span>
      <span class="file">#{esc.(filename)}</span>
      <span class="spacer"></span>
      <span id="status">Saved</span>
      <button type="button" id="theme-toggle" title="Light or dark theme">☾</button>
      <button type="button" id="toggle-preview" title="Show or hide the preview">Preview</button>
      <a href="#{base}#{filename}/raw" target="_blank" rel="noopener" title="Raw markdown in a new tab">Raw</a>
      <a href="#{base}#{filename}" id="close" title="Back to the viewer">Close</a>
      <button type="button" id="save" class="primary" title="Save (Ctrl+S)" disabled>Save</button>
    </header>
    <main>
      <textarea id="src" spellcheck="true" wrap="soft">#{esc.(raw)}</textarea>
      <article id="preview" class="document"></article>
    </main>
    <script>
    (function () {
      var src = document.getElementById('src');
      var preview = document.getElementById('preview');
      var saveBtn = document.getElementById('save');
      var statusEl = document.getElementById('status');
      var version = #{doc_version(path).to_json};
      var saved = src.value;
      var timer = null;
      var base = #{"#{base}#{filename}".to_json};

      function setStatus(text, cls) { statusEl.textContent = text; statusEl.className = cls || ''; }
      function dirty() { return src.value !== saved; }
      function refreshState() {
        saveBtn.disabled = !dirty();
        if (dirty()) setStatus('Unsaved changes', 'dirty');
      }

      function renderPreview() {
        if (document.body.classList.contains('preview-off')) return;
        var body = new URLSearchParams({ content: src.value });
        fetch(base + '/preview', { method: 'POST', body: body })
          .then(function (r) { return r.text(); })
          .then(function (html) { preview.innerHTML = html; })
          .catch(function () {});
      }

      function save() {
        if (!dirty()) return;
        saveBtn.disabled = true;
        setStatus('Saving…');
        var body = new URLSearchParams({ content: src.value, version: version });
        fetch(base + '/save', { method: 'POST', body: body })
          .then(function (r) { return r.json().then(function (j) { return { ok: r.ok, j: j }; }); })
          .then(function (res) {
            if (res.ok && res.j.ok) {
              version = res.j.version;
              saved = src.value;
              setStatus('Saved ' + res.j.saved_at);
              saveBtn.disabled = true;
            } else {
              setStatus('Not saved', 'error');
              saveBtn.disabled = false;
              alert(res.j.error || 'Save failed.');
            }
          })
          .catch(function () { setStatus('Not saved', 'error'); saveBtn.disabled = false; });
      }

      src.addEventListener('input', function () {
        refreshState();
        clearTimeout(timer);
        timer = setTimeout(renderPreview, 400);
      });

      // Tab inserts two spaces instead of leaving the textarea
      src.addEventListener('keydown', function (e) {
        if (e.key === 'Tab' && !e.shiftKey) {
          e.preventDefault();
          var s = src.selectionStart, en = src.selectionEnd;
          src.setRangeText('  ', s, en, 'end');
          src.dispatchEvent(new Event('input'));
        }
      });

      document.addEventListener('keydown', function (e) {
        if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's') { e.preventDefault(); save(); }
      });

      saveBtn.addEventListener('click', save);
      document.getElementById('toggle-preview').addEventListener('click', function () {
        document.body.classList.toggle('preview-off');
        try { localStorage.setItem('tv-edit-preview', document.body.classList.contains('preview-off') ? 'off' : 'on'); } catch (e) {}
        renderPreview();
      });
      try { if (localStorage.getItem('tv-edit-preview') === 'off') document.body.classList.add('preview-off'); } catch (e) {}

      // Light or dark theme, shared with the viewer's own toggle
      var themeBtn = document.getElementById('theme-toggle');
      function applyTheme(dark) {
        document.body.classList.toggle('dark', dark);
        themeBtn.textContent = dark ? '☀' : '☾';
      }
      try { applyTheme(localStorage.getItem('tv-theme') === 'dark'); } catch (e) { applyTheme(false); }
      themeBtn.addEventListener('click', function () {
        var dark = !document.body.classList.contains('dark');
        applyTheme(dark);
        try { localStorage.setItem('tv-theme', dark ? 'dark' : 'light'); } catch (e) {}
      });

      window.addEventListener('beforeunload', function (e) {
        if (dirty()) { e.preventDefault(); e.returnValue = ''; }
      });

      renderPreview();
      src.focus();
    })();
    </script>
    </body>
    </html>
  HTML
end
