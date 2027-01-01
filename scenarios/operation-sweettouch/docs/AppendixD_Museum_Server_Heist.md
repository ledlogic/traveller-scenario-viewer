# TRAVELLER: OPERATION SWEETTOUCH
## Appendix D: The Museum Server Heist

## D.1: Overview

<img src="img/hollis-simulator-disk.webp" alt="Hollis Strategic Simulator disk">

**Time Limit:** 10 minutes (60 combat rounds) of real-time gameplay

- **Location:** Museum of Interstellar Wars, basement server room
- **Difficulty:** Hard (multiple skill checks, time pressure, detection risk)
- **Reward:** Access to Hollis Strategic Simulator v7.3-dev

## D.2: Pre-Heist: Getting Inside (Setup Phase)

### Option 1: Jernau's "Accidental" Help

After building rapport, Jernau "forgets" his museum keycard on table

> "Oh dear, I seem to have misplaced my access badge. I'll be in my office for the next... fifteen minutes. Terrible security lapse on my part."

- Keycard grants basement access (Jernau has curator privileges)
- **Risk:** Jernau expects them back in 10 minutes (he's testing them)

### Option 2: Social Engineering

- Persuade or deceive museum security (8+ check)
- Pose as maintenance crew, IT consultants, or Imperial auditors
- Requires forged credentials (Admin 8+ or Forgery specialist)
- **Risk:** Security may verify credentials (20% chance, +10% per suspicious action)

### Option 3: After-Hours Infiltration

- Museum closes at 20:00, minimal night security
- Stealth 8+ to bypass cameras and guards
- Requires disabling alarm system first
- **Risk:** Failed stealth triggers lockdown, armed response in 2D6 minutes

### Option 4: During Public Event

- Museum hosts lectures, exhibitions, galas
- Distraction allows 1-2 PCs to slip away
- Carouse/Persuade 6+ to blend with crowd
- **Risk:** Need someone to maintain cover (split party)

## D.3: The Hack: Step-by-Step (10 Minutes)

### Physical Layout

**Basement Server Room (Museum sub-level 2):**

```text
[ELEVATOR] ─── [CORRIDOR] ─── [SECURITY DOOR] ─── [SERVER ROOM]
                   │
              [STAIRWELL]
                   │
          [MAINTENANCE ACCESS]
```

#### Room Contents

- 8 server racks (climate-controlled, humming quietly)
- Central console (Hollis Strategic Simulator main terminal)
- Security terminal (monitors access, cameras)
- Fire suppression system (halon gas, triggers on smoke/heat)
- Emergency exit (alarmed, leads to maintenance tunnels)

#### Environmental Factors

- Cold (16°C, uncomfortable without jacket)
- Loud (server fans create white noise, -1 DM to hearing checks)
- Bright (fluorescent lighting, nowhere to hide)
- Monitored (3 cameras, motion sensors, access logs)

## D.4: Minute 0-2: Physical Access

### Step 1: Reach the Server Room

**From Museum Main Floor to Basement:**

### Route 1: Elevator (Fast, Visible)

- **Time:** 30 seconds
- **Challenge:** Badge reader (Admin 6+ to use stolen/fake badge)
- **Risk:** Elevator logged (security reviews every 4 hours)
- **Detection:** 10% chance guard notices unusual elevator use

### Route 2: Stairwell (Moderate, Moderate Risk)

- **Time:** 1 minute
- **Challenge:** Door lock (Mechanic 6+ or Electronics 8+)
- **Risk:** Stairwell cameras (Stealth 8+ to avoid)
- **Detection:** 25% if on camera, reviewed every 2 hours

### Route 3: Maintenance Access (Slow, Hidden)

- **Time:** 2 minutes (cramped ducts, slow progress)
- **Challenge:** Athletics 6+ to navigate ducts quietly
- **Risk:** Duct is tight (STR 8+ or get stuck, lose 1D6 minutes)
- **Detection:** 5% (maintenance routes rarely monitored)

### Step 2: Bypass Security Door

### TL15 Biometric Security Door

### Method 1: Jernau's Keycard (If borrowed/stolen)

- **Time:** 5 seconds
- **Check:** Automatic success
- **But:** Access logged with Jernau's credentials (implicates him)
- **Note:** Jernau knows this, may be intentional on his part

### Method 2: Electronic Override

- **Time:** 1 minute
- **Check:** Electronics (computers) 10+ (difficult, TL15 security)
- **Tools Required:** Electronic toolkit
- **Success:** Door opens, no log entry
- **Failure:** Door remains locked, 30% chance triggers silent alarm
- **Critical Failure (2-):** Lockdown initiated, 1D6 minutes until security arrives

### Method 3: Biometric Spoof

- **Time:** 2 minutes
- **Check:** Electronics (computers) 8+ (if have Jernau's biometric data)
- **Requires:** Scan of Jernau's fingerprint/retina (obtained earlier)
- **Success:** Perfect bypass, appears as Jernau's legitimate access
- **Failure:** Biometric mismatch, alarm triggered immediately

### Method 4: Brute Force

- **Time:** 1 minute (using explosives or cutting tools)
- **Check:** Explosives 6+ or Mechanic 8+
- **Damage:** 3D6 to door (Armor 10, 30 hits)
- **Consequence:** LOUD (everyone knows), fire suppression triggers
- **Result:** You're in, but security responding in 1D3 minutes

**Recommended:** Use Jernau's keycard (implicate him slightly) or electronic override (clean but risky)

## D.5: Minute 2-3: Disable Monitoring

### Step 3: Handle Security Systems

**Security Terminal (separate from main server):**

### Option 1: Loop Camera Feeds

- **Time:** 1 minute
- **Check:** Electronics (computers) 8+
- **Effect:** Cameras show 10-minute loop of empty room
- **Detection:** 5% per minute that security reviews feeds
- **Note:** Buys time but not perfect (motion sensors still active)

### Option 2: Disable Monitoring Entirely

- **Time:** 30 seconds
- **Check:** Electronics (computers) 6+
- **Effect:** All monitoring goes dark
- **Detection:** 100% within 2 minutes (security notices blackout)
- **Use:** Only if planning smash-and-grab

### Option 3: Fake Maintenance Mode

- **Time:** 1 minute
- **Check:** Admin 8+ and Electronics (computers) 6+
- **Effect:** System logs "scheduled maintenance," monitoring suppressed
- **Detection:** 10% (someone might verify maintenance schedule)
- **Best Option:** Professional, buys most time

### Option 4: Ignore Security (Risky)

- **Time:** 0 seconds
- **Check:** None
- **Effect:** Work quickly, hope no one's watching
- **Detection:** 40% cumulative per minute in room
- **Use:** Only if desperate or have excellent Stealth

**Recommended:** Fake maintenance mode (professional), or loop cameras (quicker)

## D.6: Minute 3-7: Access the Server

### Step 4: Reach the Hollis Simulator

**Main Console Access:**

**Physical Security:**

- Console is locked (Mechanic 4+ to pick, or just use Jernau's keycard)
- No additional biometrics (Jernau prioritizes convenience)
- Keyboard and holographic interface

**Login Screen:**

```text
MUSEUM OF INTERSTELLAR WARS
Hollis Strategic Simulator v7.2
[Academic License]

USERNAME: ___________
PASSWORD: ___________

[Biometric Override] [Network Login] [Guest Access]
```

### Step 4a: Bypass Login (Choose one method)

### Method 1: Jernau's Credentials (If he shared them)

- **Username:** jhollis_curator
- **Password:** [The chess gambit - see below]
- **Time:** 10 seconds
- **Access Level:** Full (v7.2 official + v7.3-dev hidden partition)
- **Detection:** Logged as Jernau's session

### Method 2: Guest Access (Limited)

- **Time:** 5 seconds
- **Access Level:** Public v5.2 only (useless for PCs' needs)
- **Detection:** Legitimate use, no suspicion
- **Problem:** Can't access what PCs need

### Method 3: Network Login (Requires museum network credentials)

- **Time:** 30 seconds
- **Check:** Admin 8+ (guess/crack credentials)
- **Access Level:** v7.2 official version
- **Detection:** Depends on whose credentials used

### Method 4: Hack the Login

- **Time:** 2 minutes
- **Check:** Electronics (computers) 10+ (TL15 security)
- **Access Level:** v7.2 official, may find v7.3-dev with deeper digging
- **Detection:** 20% chance triggers intrusion alert
- **Effect Dice:** 8+ grants root access

### Method 5: Physical Data Extraction

- **Time:** 3 minutes
- **Check:** Electronics (computers) 8+ and Mechanic 6+
- **Effect:** Pull physical storage drives, copy later
- **Detection:** 60% (server monitoring detects hardware removal)
- **Problem:** Data encrypted, need decryption later

### The Chess Gambit Password

#### If PCs try to crack Jernau's password

#### Investigate or Science (game theory) check

- **6+:** Remember Jernau mentioned "famous chess gambit, 8 characters"
- **8+:** Recall famous gambits: "Sicilian," "Queen's," "King's," "Grünfeld Defence"
- **10+:** Note Jernau's personality - he'd choose elegant, aggressive gambit

#### Most Likely Passwords (Try in order)

- Sicilian (8 characters, most famous gambit) - CORRECT
- Queens12 (Queen's Gambit + numbers)
- KingsPwn (King's Pawn opening)
- Grunfeld (Grünfeld Defense, 8 characters)

#### If PCs get stuck

- **Jernau's earpiece (if they borrowed his eyewear) whispers:** *"Defense declined? Acceptance might serve you better. The Sicilian approach..."*
- **Or:** Allow INT check 8+ to remember Jernau wore Sicilian-style clothing (all black = Sicilian Defense symbolism)

**On Login Success:**

```text
Welcome, Dr. Hollis
Last login: 1117.047 14:22:18

[Strategic Simulator v7.2] [Historical Database] [Settings]
[Research Tools] [Export Data] [System Diagnostics]

Hidden partition detected. Access? [Y/N]
```

## D.7: Minute 7-9: Find and Extract Data

### Step 5: Navigate to v7.3-dev

**Finding the Hidden Partition:**

**Obvious Path (If using Jernau's login):**

- **System automatically prompts:** "Hidden partition detected"
- Simple Y/N choice
- **Time:** 5 seconds

### Detective Work (If hacked in)

- **Check:** Investigate 8+ or Electronics (computers) 8+
- Notice storage discrepancy (2.4 petabytes used, only 1.8 visible)
- Find hidden partition through file system analysis
- **Time:** 1 minute
- **Failure:** Miss v7.3-dev entirely, only get v7.2

### Access Hidden Partition

```text
WARNING: Unauthorized Research Files
v7.3-dev (Development Build - CLASSIFIED)

Features:
- Real-time political modeling
- Predictive conflict analysis
- Living commander psychological profiles
- Economic warfare simulations
- [RESTRICTED] Imperial defeat scenarios

Access requires secondary authentication.
Enter passphrase: ___________
```

**Secondary Passphrase:**

**This one's personal. PCs need insight into Jernau:**

### Clues (From earlier interactions)

- Jernau mentioned 1002 Battle of Dingir trauma
- He studies game theory and human irrationality
- His dissertation was on "Rim War Endgames"

**Possible Passphrases (Science check 10+ or good roleplay guess):**

- unwinnable (8 characters - his book title "The Unwinnable Game")
- apophenia (10 characters - seeing patterns in chaos)
- endgame02 (9 characters - references 1002 battle)
- sacrifice (9 characters - game theory concept, personal meaning)

**If PCs Fail:**

- 3 attempts allowed, then lockout
- **Jernau's earpiece AI might hint:** "Pattern recognition sometimes requires accepting the game is unwinnable..."
- Or allow Electronics (computers) 12+ to bypass (very difficult)

**Correct Passphrase Grants Access:**

```text
v7.3-dev UNLOCKED

Current Simulations Running:
1. "Dingir Subversion Scenarios (1117.040-present)" - 94% complete
2. "Vegan Autonomous Succession Probability Matrix" - 78% complete
3. "Post-Strephon Imperial Stability Analysis" - 62% complete
4. "Solomani Rim Strategic Assessment (Updated Daily)" - Continuous

Select simulation to view: ___
```

### Step 6: Extract the Data

**What PCs Can Do (Choose based on goals):**

### Option 1: View Dingir Simulation

- **Time:** 2 minutes (skim results)
- **Benefit:** See Jernau's analysis of current situation

**Info Gained:**

- Success probability estimates (updated daily)
- Imperial response predictions
- Optimal timing recommendations
- Risk assessment of key decisions
- **Can't Take:** Just viewing, no physical copy

### Option 2: Copy Specific Files

- **Time:** 1 minute per simulation
- **Check:** Electronics (computers) 6+
- **Storage:** Requires high-capacity data crystal (1 TB minimum)
- **Size:** Each simulation is 50-200 GB
- **Detection:** 10% per file (system logs data transfers)

### Option 3: Copy Entire v7.3-dev

- **Time:** 4 minutes
- **Check:** Electronics (computers) 8+
- **Storage:** Requires 5 TB data crystal (expensive, TL14+)
- **Benefit:** Complete strategic simulator for later use
- **Detection:** 40% (massive data transfer obvious)
- **Problem:** Still need computing power to run it later

### Option 4: Install Backdoor

- **Time:** 2 minutes
- **Check:** Electronics (computers) 10+
- **Benefit:** Remote access to simulator anytime
- **Detection:** 15% initially, 5% per week Jernau notices
- **Risk:** If discovered, traces back to PCs

### Option 5: Sabotage

- **Time:** 1 minute
- **Check:** Electronics (computers) 8+
- **Effect:** Corrupt v7.3-dev, deny Jernau/Erika this tool
- **Consequence:** Jernau has backups (48 hours old), but creates delay
- **Moral:** Destroy valuable strategic resource? Jernau will know.

### What the Dingir Simulation Shows (If PCs view it)

```text
SCENARIO: Solomani Subversion of Dingir (1117.047)
Simulation Date: 1117.047 06:00

PREDICTED OUTCOMES:

If Duke Robert returns by Day 8:
- Imperial Victory: 78%
- Solomani Victory: 12%
- Stalemate: 10%

If Duke Robert delayed until Day 12:
- Imperial Victory: 45%
- Solomani Victory: 38%
- Stalemate: 17%

If GabaTemu subverted before Day 10:
- Solomani Victory: 62%
- Imperial Counter-coup: 28%
- Chaos/Fragmentation: 10%

CRITICAL FACTORS:
1. Vegan Autonomous District alignment (Currently: 40% pro-Imperial, 35% pro-Solomani, 25% neutral)
2. Hresh community support (Currently: Leaning neutral, persuadable)
3. Commander Erika haut-Beaudoin investigation progress (Currently: 60% to identifying operatives)
4. Naval reinforcement timing (Variable: 6-14 days)

OPTIMAL SOLOMANI STRATEGY:
- Subvert GabaTemu: Day 8-9 (balance preparation vs Duke's return)
- Secure Vegan support: Before Day 7 (crucial alliance)
- Neutralize Erika: Day 6-8 (before investigation completes)
- Coordinate military action: Day 9-10 (maximum chaos, minimum response time)

SUCCESS PROBABILITY: 62% (if optimal timing achieved)

NOTES: Simulation cannot account for human irrationality, unexpected events, or individual heroism/cowardice. Treat as strategic guidance, not prophecy.

Last updated: 1117.047 03:15
```

**PCs' Reaction:** "He's been simulating our exact mission. And he knew we'd see this."

## D.8: Minute 9-10: Escape

### Step 7: Clean Up and Exit

**Covering Tracks (Time Critical):**

### Option 1: Erase Logs

- **Time:** 30 seconds
- **Check:** Electronics (computers) 8+
- **Effect:** Delete evidence of access
- **Risk:** 25% incomplete deletion (forensics can recover)
- **Problem:** Absence of logs is suspicious to Jernau

### Option 2: Fake Logs

- **Time:** 1 minute
- **Check:** Admin 10+ and Electronics (computers) 8+
- **Effect:** Logs show Jernau accessed his own system
- **Risk:** 10% (if Jernau reviews carefully, he'll notice discrepancies)
- **Benefit:** Most plausible (Jernau uses system frequently)

### Option 3: Blame Someone Else

- **Time:** 1 minute
- **Check:** Deception 10+ and Electronics (computers) 8+
- **Effect:** Logs show different user accessed system
- **Risk:** If false user has alibi, investigation intensifies
- **Creative:** Frame a known SolSec agent (create false flag)

### Option 4: Leave Honestly

- **Time:** 10 seconds
- **Effect:** Logs show exactly what happened
- **Benefit:** If Jernau gave implicit permission, he won't report it
- **Risk:** If you misread him, he reports to Erika immediately

**Recommended:** Fake logs showing Jernau (he expects this), or leave honestly (if you trust him)

### Physical Exit

#### Retrace Entry Route

**Time:** 1-2 minutes (depending on route)

**Complications:**

- If maintenance mode expires, cameras now active
- If took too long (>10 minutes), Jernau might send security check
- If triggered any alarms, guards converging on location

#### Stealth Exit

- **Check:** Stealth 6+ (or 8+ if cameras active)
- **Rushed:** If over time limit, DM-2 to check
- **Success:** Clean getaway, meet Jernau casually upstairs
- **Failure:** Spotted by guard/camera, must talk/bribe/flee

**Meeting Jernau After (If within 10 minutes):**

*[Jernau sitting in museum café, sipping coffee, reading on dataslate]*

*[Looks up as PCs approach, slight smile]*

> *"Ah, there you are. Find the exhibits... enlightening?"*

*[Adjusts eyewear, glances at data crystal if visible]*

> *"I see you took advantage of our extensive digital archives. Good. Knowledge should be shared. Though I hope you were... selective. Some files are more volatile than others."*

*[Leans in, voice lowering]*

> *"My system logs show I accessed v7.3 about... eight minutes ago. Curious. I don't remember doing that. Must be getting forgetful in my old age."*

*[Sits back, resumes normal volume]*

> *"I trust you found what you needed? Or at least, enough to make interesting decisions? Because that's what matters, not perfect information, but sufficient information to play well."*

*[Pause]*

> *"You have, what, 62% chance of success? According to a simulation someone ran recently. Those aren't bad odds. I've seen people win with worse. I've also seen people lose with better."*

*[Finishes coffee]*

> *"Good luck. And do try to minimize civilian casualties. My simulator can't calculate guilt, but I suspect you can."*

## D.9: Failure States

### What Goes Wrong (And Consequences)

#### Minor Failure: Detected But Escaped

- Security footage of PCs in basement
- Erika receives report within 6 hours
- Investigation intensifies (DM-2 to avoid detection going forward)
- Jernau questioned (claims ignorance, may or may not believe him)

#### Moderate Failure: Caught in the Act

- Museum security arrives during hack
- **Options:** Fight (2D6 guards, Combat 1, cloth armor, stunners), Talk (Persuade/Deception 10+), Flee (chase scene)
- **If captured:** Detained, questioned, turned over to Naval Intelligence (Erika)
- **If escaped:** Manhunt begins, PCs are burned (must abort or go deep underground)

#### Major Failure: System Lockdown

- Critical fail triggered full museum lockdown
- Exits sealed, suppressant gas deployed (END check 8+ or unconscious)
- Heavy security response (Imperial Marines, 2D6 minutes)
- **If captured:** Serious charges, interrogation, mission blown
- Jernau's reputation damaged (may become hostile)

#### Critical Failure: Catastrophic

- Data corruption or explosion (if used explosives/brute force)
- Hollis Strategic Simulator destroyed or heavily damaged
- Jernau becomes implacable enemy
- Naval Intelligence full investigation
- Multiple factions now hunting PCs
- Mission difficulty increases dramatically

#### Success But Complicated

- Got data but took >10 minutes
- Jernau notices discrepancies in logs
- He doesn't report PCs, but expects "payment" (favor owed)

> "You've seen my work. Now I want to see yours. Keep me informed of your progress. Consider it... consultancy."

## D.10: Rewards for Success

### Strategic Intelligence

- Complete analysis of Dingir situation
- Optimal timing for operations (Day 8-9)
- Success probability estimates
- Risk assessments for key decisions

### Tactical Advantage

- Know that Erika's investigation is 60% complete
- Understand Duke Robert's return timeline matters critically
- Vegan/Hresh persuasion is crucial (simulator confirms)
- Naval reinforcement timing (6-14 day window)

### The Simulator Itself (If copied)

- Can run own scenarios
- Test different approaches before executing
- Predict Imperial responses
- **Limitation:** Need TL14+ computer to run it

### Jernau's Implicit Approval

- He let them do this (or at least didn't stop them)
- May provide future assistance
- Respects their boldness/cleverness

> *"You're playing an interesting game. I want to see how it ends."*

### Metagame Knowledge

- Referee can show players Jernau's simulation results
- Creates dramatic irony ("We have 62% chance of success")
- Adds pressure (they know the odds)
- Makes decisions feel weightier

## D.11: Playing Notes

### Pacing the 10 Minutes

**Real-Time Option:** Use actual timer, 10 minutes of table time. Creates genuine pressure. Players will make mistakes, argue, panic, just like characters would.

**Cinematic Option:** Describe time passing, use dramatic timing. "You have about 8 minutes left..." Make skill checks feel tense without actual clock.

**Flexible Option:** Start with time limit, but allow slight extensions for good roleplay or clever solutions. The 10 minutes is guideline, not straitjacket.

### The Meta-Question

### Should PCs Know Their Success Odds?

#### Yes (Show them simulation)

- Creates dramatic irony
- Players know stakes

"62% chance" becomes running joke/curse

Makes failures feel inevitable, successes miraculous

**No (Keep it secret):**

- Maintain mystery
- Players don't know if they're winning
- More tension from uncertainty
- Reveal odds afterward ("You had 62%... and beat them!")

**Compromise:**

- Show vague results ("favorable odds if optimal timing achieved")
- Give specific numbers for some factors, not overall
- Let them figure out they have ~60% chance through deduction

## D.12: Aftermath Hooks

### What Happens Next

#### If Successful and Undetected

- PCs have strategic roadmap for mission
- Jernau becomes recurring adviser (willing or not)
- Can reference simulation throughout scenario
- **Final act:** Do PCs beat the 62% odds?

#### If Successful But Detected

- Erika knows someone accessed museum systems
- Investigation intensifies
- Jernau questioned (maintains innocence? Implicates PCs? Stays neutral?)
- PCs must work faster, under scrutiny

#### If Failed

- Must find alternative intelligence source
- Or proceed without strategic guidance (harder)
- Jernau may offer limited help (guilt over PCs' capture?)
- Or become obstacle (if they damaged his work)

**If PCs Ask Jernau Directly (Instead of hacking):**

> *"You want me to predict your mission's success? How delightfully recursive."*

- *May run simulation in front of them*
- *May demand price (future favor, intellectual honesty, something personal)*

> *"I'll show you the odds. But odds aren't certainty. You'll still have to play the game."*

> *"Breaking into my server? Clever. But here's the thing about strategic simulators, they can predict what rational actors will do. The question is: are you rational actors? Or are you going to surprise me? I do so enjoy surprises. They're the only thing my models can't calculate."*

Dr. Jernau Hollis, after discovering (or pretending to discover) someone accessed v7.3-dev

---

## D.13: Encounter: Kira Vasquez, the Graduate Student
**Ph.D. student, Kiran's niece · Mid-20s**

<img src="img/kira-vasquez.webp" alt="Kira Vasquez, graduate student">

Just as you're navigating the hidden partition prompt, the server room door opens. A young woman in her mid-twenties enters, carrying a data crystal and wearing a University of Dingir lanyard. She's clearly a graduate student, disheveled hair, coffee-stained shirt, the exhausted look of someone pulling an all-nighter on her dissertation. She freezes when she sees you at Dr. Hollis's terminal, her eyes widening.

> "Oh! I... I didn't know anyone was here. Dr. Hollis said I could run my simulation tonight, he's usually gone by now." She glances nervously at the screen, then at you, then at the door, clearly trying to decide what to do. Her hand hovers near her comm unit. "Are you... new research assistants? I don't think we've met. I'm Kira Vasquez, wait, Vasquez, like Kiran? Yes, his niece. I'm doing my dissertation on tactical simulations of the Fourth Interstellar War..."

She trails off, noticing the data crystal in your hand, the hidden partition warning on the screen, the way you're positioned between her and the door. Her expression shifts from confused to uncertain to something like understanding, and fear. "You're not supposed to be here, are you?" Her voice drops to a whisper. "Look, I... I don't want trouble. Dr. Hollis has been good to me. If you're doing something that'll hurt him, I can't just... but if you're not..." She's clearly wrestling with what to do, hand still near that comm unit. "What exactly are you doing?"

### The Challenge: PCs must decide in seconds

**Options:**

- **Persuade her (8+):** "We're helping Dr. Hollis with classified research"
- **Bribe her (6+):** Offer credits to forget she saw anything
- **Threaten her (Persuade 8+):** Ensure her silence (makes her hostile, traumatized)
- **Recruit her (10+):** Convince her they're doing something important
- **Distract her (Deception 8+):** "Dr. Hollis sent us, here's his keycard..."
- **Incapacitate (Combat or Medic):** Stun/drug her (dark path, time-consuming)
- **Run:** Abort mission, flee before she calls security
- **The Kiran Connection:** If PCs helped Kiran earlier (or know about his sister Anjali), mentioning family creates instant rapport (DM+2).
- **What She Knows:** As Kiran's niece, she might sympathize with frustration over Imperial bureaucracy, making recruitment easier.
- **Time Cost:** This interaction takes 1-2 minutes, eating into the 10-minute window.

---

## D.14: Encounter: Officer Mira Kolstadt
**Campus security · Age 28**

<img src="img/mira-kolstadt.webp" alt="Officer Mira Kolstadt">

**Age:** 28 | **Homeworld:** Dingir (1.42g native)

**Characteristics (99A886):**

| | STR | DEX | END | INT | EDU | SOC |
|--|-----|-----|-----|-----|-----|-----|
| Score | 9 | 9 | 10 | 8 | 8 | 6 |
| DM | +1 | +1 | +1 | +0 | +0 | +0 |

**Skills:**

| Skill | Lvl |
|-------|-----|
| Admin | 1 |
| Athletics | 0 |
| Athletics (strength) | 2 |
| Gun Combat | 0 |
| Gun Combat (energy) | 2 |
| Melee | 0 |
| Melee (bludgeon) | 1 |
| Persuade | 1 |
| Recon | 1 |

### Equipment

- **Laser Pistol** (TL11): Attack +3, Damage 3D6+3, Range 30m, Magazine 100 shots, Zero-G (CSC23:149)
- **Cloth Armor** (TL10, under uniform): Protection 8 (CSC23:13)
- **Stunstick/Baton** (TL8): Attack +2, Damage 2D6+1, Stun (CSC23:133)
- **Commlink**: Connected to campus security
- **Handcuffs**: TL12 electronic restraints
- **ID Scanner**: Verifies credentials

### Combat Stats

- **Hits:** 28
- **Initiative:** DEX +1
- **Armor:** 8 (cloth armor under uniform jacket)

### Appearance

Blonde hair in practical ponytail, wire-frame glasses, athletic build from high-gravity training, navy blue university police uniform, alert professional demeanor.

### Behavior

- **Professional:** Follows protocols, calls for backup if needed
- **Cautious:** Won't escalate unless threatened
- **Local:** Knows campus layout, regular patrol routes
- **Observant:** Notices people who don't belong (Recon 1)

### Typical Response

- Verbal challenge: "Campus security. May I see your ID?"
- If suspicious: Calls for backup, maintains distance
- If threatened: Draws laser pistol, aims center mass
- If attacked: Shoots to incapacitate, requests emergency response

**Backup Arrives:** 1D6 minutes (2-4 additional officers, similar stats)

**Quick Encounter Note:** She's doing her job, not looking for trouble. PCs with convincing credentials (Admin 6+ or real university IDs) can talk their way past. If PCs run or attack, she'll pursue/report immediately.

---

## D.15: Hollis Strategic Simulator v7.3: Storage Architecture

Given Jernau's personality, the political sensitivity of the software, and Traveller's TL15 tech level on Dingir, here's what makes sense:

### Primary Installation: Museum Secure Server

- **Location**: Museum of Interstellar Wars basement level, hardened server room
- **Security**: Biometric access, isolated from planetary network
- **Capacity**: Full version with complete historical database (petabytes of battle data)

### Why here?

- Official academic project (legitimate institutional backing)
- Physical security (museum has its own protection)
- Computing power for complex simulations
- Plausible deniability ("It's research equipment")

### Personal Access: Distributed Architecture

**Jernau's Eyewear (Primary Interface):**

- Runs lightweight client version
- Connects to museum server via encrypted quantum link
- Can run limited simulations locally (10-20 year projections, small-scale engagements)
- **Advantage**: Always accessible, appears to be just reading glasses
- **Limitation**: Needs museum server for heavy computation

**Earpiece AI (Companion System):**

- Contains stripped-down heuristic engine
- Provides real-time strategic analysis without server connection
- "Whispers" suggestions based on pattern matching
- **Limitation**: No deep simulation, just pattern recognition

**Personal Dataslate (Backup):**

- Encrypted portable storage
- Contains v6.8 (older stable version)
- Can run offline but slower, less accurate
- **Security**: Triple-encrypted, biometric lock, self-destruct if tampered

### Shared Research Access: Academic Network

**University of Dingir Repository:**

- Hosts v5.2 (public academic version)
- Available to graduate students and researchers
- Missing proprietary algorithms and classified data
- Limited to historical scenarios only (no predictive modeling)

**Imperial Navy Consultant Access:**

- v7.0 (official Navy version)
- Installed on classified Navy systems
- Jernau has remote access for consultancy work
- **Critical**: This version has real-time fleet position data
- Heavily monitored by Naval Intelligence

### The Secret Version: v7.3-dev

**Location**: ??? (Jernau won't say)

**This is the cutting-edge development version with controversial features:**

- Predictive modeling of current political situations
- Psychological profiling of living commanders
- Economic warfare simulations
- **The illegal part**: Runs scenarios involving Imperial defeat

**Possible locations:**

- **Hidden partition on museum server** (risky, but convenient)
- **Off-site secure location** (private data haven, expensive)
- **Distributed across multiple nodes** (no single point of failure)
- **His apartment** (personal server, vulnerable to raids)
- **Encrypted in plain sight** (steganographically hidden in museum exhibit data)

### Most Likely: Hybrid Approach

- **Primary**: Museum server (official v7.2)
- **Development**: Hidden partition on museum server (secret v7.3-dev)
- **Backup**: Personal dataslate with v6.8
- **Emergency**: Encrypted upload to dead-drop server off-world
- **Access**: Eyewear + earpiece provide interface to all versions

### The Strategic Implications

### For PCs this means

**If they want the simulator:**

- **Easy**: Access public v5.2 (University network, limited usefulness)
- **Medium**: Steal/copy Jernau's dataslate (requires getting close to him)
- **Hard**: Hack museum server (physical security, biometrics, isolated network)
- **Clever**: Convince Jernau to give them access (requires trust)
- **Desperate**: Kidnap Jernau, force him to run simulations

**If they want to use it against him:**

- Erika could subpoena museum server access (legal authority)
- Naval Intelligence could audit his Navy consultant version
- Someone could expose v7.3-dev's illegal predictive modeling
- Could plant false data in his feeds (poison the well)

**If they want to destroy evidence:**

- Museum server is backed up (weekly, off-site)
- Jernau's personal copies are distributed
- Would need to eliminate ALL versions simultaneously
- Destroying it might anger powerful people (Navy uses it)

### The Scene Where This Matters

### Act 2: PCs Need Strategic Analysis

- **PC:** *"Can you run a simulation? Show us what happens if we..."*
- **Jernau**: *[Touches eyewear, slight frown]*

> *"The museum server can handle that, but it's monitored. Basic security logging, who accesses what, when. Academic oversight, you understand. Nothing sinister, just... institutional policy."*

*[Reaches into jacket, pulls out slim dataslate]*

> *"However, I maintain a personal backup. Older version, v6.8, but fully functional for historical scenarios. Runs locally, no network connection, no logs."*

*[Slight smile]*

> *"What you're asking me to simulate isn't exactly historical, though, is it? That would require v7.3. Which, officially, doesn't exist. Officially."*

*[Pause, listening to earpiece]*

> *"My earpiece is suggesting you're about to ask where that hypothetical version might hypothetically reside. And I'm hypothetically not going to tell you. But if you had, say, thirty minutes of undisturbed access to my eyewear..."*

*[Removes glasses, sets them on table]*

> *"...I might need to visit the restroom. Museum coffee goes right through me. Terrible security practice, leaving one's personal computing device unattended. But I'm a trusting soul."*

*[Walks away, then calls back]*

> *"Oh, the password is... well, you're clever people. You'll figure it out. Hint: it's a famous gambit from chess. Eight characters."*

*[Leaves]*

---

*Last updated: 2027-01-01*
