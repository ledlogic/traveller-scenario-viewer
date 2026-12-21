# TRAVELLER: NOVEM PORTUS SPATIALES
## Appendix A — The Nine Ports (Puzzle & Handout)

## A.1 — WHAT THE PORTS ARE

**A note on the word.** Torvald called the nine pieces *portus*: openings through which a signal passes. In this document a capital-P **Port** always means one of the nine pieces of the build. A starport is always "starport", "the station" or "the field" where confusion is possible.

**Forks and the Big Splash.** Since 1094 the Torvald Builds have been copied, adapted and experimented on across hundreds of systems, and thousands of forks now circulate. Almost nobody could work out what the code was for, so most forks were cut down into rudimentary programs that do what their splash screens suggest and nothing more. A handful of senior developers know that one fork is different: the original nine Ports that Torvald seeded herself. They call it **the Big Splash**. Most developers who hear the name take it for a joke about the 1090s' resurgent software fashion for splash screens. It is a warning about what happens when all nine are run together.

**Release .45, "For an Angel".** The Big Splash is Torvald's last release, tagged in 1094 as minor version **45**. Developers who know it call it simply ".45", affectionately, the way old hands name a favourite release. Its release tag carries a name, **For an Angel**. Nobody outside the three builds' keepers has wondered who the angel was. Every fork in circulation descends from .45, so finding the tag proves nothing on its own; the junk forks carry it too.

**An e-werk.** Among those who have read it closely, .45 is counted an **e-werk**: an electronic total work, in the old sense of a work that joins every art into one. It is at once a manifesto of digital technology and a work of philosophy, literature, music and computer science. Its comments read as essays; its commit messages as a diary; its Port headers, chanted, keep time like a score; its splash screens are a cycle of nine drawings; and its code is beautiful enough that developers study it for the craft alone. That is why the Big Splash has collectors, a society that chants it, and a scholar willing to kill for it. None of them knows that the parts they most admire, the music in the headers and the strangeness in the structure, are the parts Torvald did not write.

The three copies in the Pankow system are the Big Splash. Each is named in its own way, after its owner, its moon or its house:

| Build | Named after | Custodian | Location |
|---|---|---|---|
| **Baltic build** | its owner, Dr. Anselm Baltic | Baltic, then the crew | A sealed portable core, handed over at the *Lithic Club* on Pankow Highport and carried aboard the *Marginalia* from Act One |
| **Kell build** | its place, the moon Kell | Tobiah Fenn | The machine room at Outstation 3, half-buried in a crater wall on Kell, a few hours out from Pankow |
| **Tessel build** | its house, Tessel House | Dame Ottoline Kesh | The vault under Tessel House, Vaderwall's consulate, at the edge of the old quarter of Pankow Downport |

**What a build is.** A build is one complete copy of Torvald's nine-Port control program, together with the hardware it runs on. Torvald wrote the program around 1090 to run her survey instruments and the first-landing tower on Schaut: in the old engineering sense, a control program, the software that reads sensors and drives equipment through its input and output channels. The nine Ports are those channels. A build has three layers, and players will meet all three:

- **The hardware.** Nine Schaut-grade processor boards, one per Port, in a rack with a power supply and a backup cell. The Baltic build's rack is sealed in a portable core; the Kell build's sits in Outstation 3's machine room; the Tessel build's is in Kesh's vault.
- **The committed code.** The program as Torvald and later developers wrote and committed it: Port headers, ref hash IDs, comments and commit history. This is what can be read, copied and appraised, and what Lukas "Prof" Corr's database tracks.
- **The running program.** What the boards are actually doing now, after twenty-two years without a break. It has drifted far from the committed code, it cannot be saved or copied, and it is gone the moment the boards lose power (§A.2).

To anyone in 1116 a build looks like an old control program on unusually expensive chips. Only the running program is the Big Splash.

Each is nine Ports, I to IX, and each Port is one of two kinds:

- **T (Torvald):** her own careful imitation. Works as ordinary code. Does nothing.
- **N (native):** a transcription of the Lattice's own signal. Structured like nothing a person would write.

**Ref hash IDs.** Every Port header carries a ref hash ID identifying its author. The developer registry attributes all of them to Torvald, under three *registered* identities: one recorded as male, one as female, and one with no gender recorded at all, flagged as unspecified. Developers assume one woman used three accounts.

- The **male and female identities** are Torvald's own. She used both on her imitation (T) Ports, so the scattered copies would look like the work of unconnected authors.
- The **neuter identity** is on every native (N) Port. It is not Torvald. It is the Lattice, which signed in her name because hers was the only name it had been given.
- The **forged Port IX** in the Baltic build carries the neuter ref hash, copied by Torvald onto her own code.

**Merkle trees.** Every build also carries a Merkle tree: a fingerprint of its committed code. Each Port's code, without its header, is hashed; those nine hashes are the tree's leaves; pairs of hashes are hashed together up to a single **root hash** for the whole build. Two builds with the same root have identical committed code. If the roots differ, comparing the tree branch by branch shows which Ports differ in a few steps, without reading a line of code. Torvald's T copies of any one Port are identical in every build that holds one, so their leaves match.

- **What it shows.** Compared leaf by leaf, the Baltic and Kell trees differ at Ports I, II, IV, V and VII: every Port where one build has an N. It does not say which side is N; that still takes the ref hashes and the Difficult (10+) reading.
- **What it gives away.** Port IX's leaf is the same in all three builds. The Baltic IX carries the neuter ref hash, but its header is not part of the leaf, and its code is Torvald's T code, the same as the Kell and Tessel IX. It is the only "native" Port whose leaf matches a T copy. That is the forgery, found by arithmetic rather than by eye.
- **What it cannot show.** A root hash covers only committed code. The running program has drifted for twenty-two years and cannot be hashed (§A.2), so a matching root proves the committed code is the Big Splash and says nothing about what is actually running.

**Splash screens.** Splash screens were the 1090s' resurgent software fashion: an old idea revived, until almost every program, even a command-line one, opened with a drawing. Nobody in 1116 finds it odd that each Port draws one when it runs. Torvald drew them all as mnemonics. The images differ slightly between the T and N versions of the same Port. Only three are drawn as handouts: Port III, the Key, Port IV, the Door, and Port IX, the Tower; the other six are described in words. In the N Door the door stands open; in the T Door it is bricked up. In the T Key a figure holds the key in one hand, poised over a keyboard. In the N Key the key hangs on a cord at the figure's neck, and both hands are free over a mouse and digitising pad. Torvald always worked at the keyboard and disliked the mouse, so anyone who knew her habits sees at once that she would not have drawn the N version that way. Port IX's tower is the same in every build, the forged IX included, because Torvald drew the forgery herself.

---

## A.2 — CODE, COMMENTS AND COMMITS

A program in 1116 carries three layers of its authors' handwriting, and the Big Splash can be read through all three.

- **The code:** the instructions themselves.
- **Comments in the code:** notes an author leaves beside the instructions for whoever reads them next. Torvald's imitation (T) Ports are full of them: careful, dry, now and then funny. The native (N) Ports have none at all.
- **Commits and commit messages:** every change to a program is saved as a commit, stamped with the author's ref hash ID and a short message saying what changed and why. A program's commit history is its provenance: who touched it, when, and what they said they were doing.

**What the commit histories show**

| Port kind | Commit history |
|---|---|
| T (Torvald's imitations) | Dozens of commits over four years, under her male and female identities. The messages are in two distinct voices, one terse and one chatty, and an expert can tell they are the same woman. |
| N (native) | A single commit each, under the neuter identity, with no message. The code arrives complete, as if it had always existed. |
| Baltic's Port IX (the forgery) | The only neuter-identity Port with a commit message. It is one word, in Torvald's style: *"Sorry."* |
| The junk forks | Thousands of later commits by other developers, stripping and "fixing" the native Ports, with messages like *removed dead code* and *simplified splash handler*. |

**Committed code and running code.** Each of the three Big Splash builds has been running without a break since 1094, on the Schaut-grade hardware it lives in. In twenty-two years the running program has drifted away from its committed code: the native Ports have grown, rewired and learned, and none of that was ever committed. The committed code is the only thing anyone can copy, and a copy of it is just one more junk fork. The running program is the real build.

- **Power is everything.** If a build's hardware loses power, the running state is gone. When the power returns, the machine boots the committed code, and the build is no better than the thousands of forks.
- **Backup power, no backup storage.** Every build has a backup power cell; the Baltic core's runs for 72 hours away from mains or ship power. None has backup storage: the running state lives in the Schaut-grade substrate itself, and cannot be saved anywhere else.
- **Moving a build** means moving its powered hardware. Pulling a board safely needs a hot-swap rig that keeps it powered in transit.

**Lukas "Prof" Corr's database.** His provenance database holds more than code and comments. It holds the commit histories and commit messages of every Torvald fork he has appraised or bought records of. With it he can trace a fork's lineage commit by commit back to 1094, which is how he recognises the Big Splash, and how he can notice the one native Port that apologises.

---

## A.3 — REFEREE MASTER GRID

| Port | Torvald's name | Image | Baltic build | Kell build | Tessel build |
|---|---|---|---|---|---|
| I | Listen | A figure with a finger to its lips | **N** | T | T |
| II | Carrier | A walker on a road with no end | T | **N** | T |
| III | Key | A figure with a key, seated at a computer | T | T | **N** |
| IV | Door | A seated figure before a door | **N** | T | T |
| V | Turn | A wheel with nine spokes | T | **N** | T |
| VI | Weigh | A balance with one empty pan | T | T | **N** |
| VII | Yield | Two figures at a table | T | **N** | T |
| VIII | Witness | An open eye over a plain | T | T | **N** |
| IX | Name | A tower under two moons | **F** | T | T |

**F** is the forgery: Torvald's imitation, dressed to pass as native. The true IX is the crystal in the sealed room on Schaut (Chapter 6, §6.6). Its Merkle leaf matches the T leaves for Port IX in the other two builds, which gives players a second route to the forgery besides the identical splash screen (§A.1).

---

## A.4 — CHECKS

| Task | Check |
|---|---|
| Read a build's nine ref hash IDs, and see that three carry the neuter identity | Average (8+) Electronics (computers) (1D hours, EDU) |
| Recognise a copy as the Big Splash, not one of the thousands of junk forks | Average (8+) Electronics (computers) (1D hours, EDU); DM+2 for Lukas "Prof" Corr, whose database holds the commit histories of a dozen junk forks |
| Show that the neuter Ports are not written the way a person writes code | Difficult (10+) Electronics (computers) (1D hours, INT) |
| Compare two builds once the method is known | Average (8+) Electronics (computers) (1D hours, INT) |
| Recognise N Ports as a recorded signal | Average (8+) Science (cybernetics) or Science (xenology) (EDU) |
| Spot that Baltic IX is forged, from the code alone | Formidable (14+) Electronics (computers) (1D hours, INT) |
| Spot that Baltic IX is forged, from its commit message, using Lukas "Prof" Corr's database | Difficult (10+) Electronics (computers) (1D hours, EDU): it is the only native Port with a message (§A.2) |
| Trace a build's commit history back to 1094 | Average (8+) Electronics (computers) (1D hours, EDU); DM+2 with Lukas "Prof" Corr's database |
| Compare two builds' Merkle trees, and find which Ports differ | Average (8+) Electronics (computers) (1D hours, EDU); DM+2 for Lukas "Prof" Corr, whose database holds Merkle roots for every fork he has appraised |
| Spot that Baltic IX is forged, from its Merkle leaf matching the T copies | Difficult (10+) Electronics (computers) (1D hours, INT), once two builds' trees have been compared; Average (8+) for Lukas "Prof" Corr |
| Spot it with all three grids completed | Difficult (10+): IX is the only N Port whose image is *identical* to the T versions |
| Spot it after reading Kesh's page | Automatic: "I have kept the ninth to myself" |

**Helping:** one assistant with the relevant skill at 1 or better gives DM+1 (task chains, CR22:63).

---

## A.5 — PLAYER HANDOUT

Print one copy. Players mark each cell **T**, **N** or **?** as they examine each build.

| Port | Image seen | Baltic | Kell | Tessel |
|---|---|---|---|---|
| I | | | | |
| II | | | | |
| III | | | | |
| IV | | | | |
| V | | | | |
| VI | | | | |
| VII | | | | |
| VIII | | | | |
| IX | | | | |

---

## A.6 — WHAT EACH PORT SAYS

For when the players ask, or when the Lattice speaks.

| Port | Meaning in the handshake |
|---|---|
| I | *I am quiet. I am listening.* |
| II | *This is the wave I will speak on.* |
| III | *This is how to read me.* |
| IV | *I am open to you.* |
| V | *It is your turn.* |
| VI | *This is how much of me there is.* |
| VII | *I give way. You give way.* |
| VIII | *I see you. Say that you see me.* |
| IX | *This is who is speaking.* |

---

## A.7 — WHY THE PORTS CANNOT SIMPLY BE DEBUGGED

The obvious question at the table is why nobody has just stepped through the code to see what the other Ports do. The answer is that the Big Splash was never meant to run one Port at a time.

- **It cannot be stopped.** Stepping through a program means pausing it. Pause a running build, or power it down, and its running state is lost (§A.2). What is left to debug is the committed code, which is not the build.
- **Parallel by design.** The nine Ports are built to run in parallel, at near simultaneity, on a special substrate: the Schaut-grade cores each build lives on. Run alone, or in sequence, a Port degrades into the rudimentary program its splash screen suggests. That is how the thousands of junk forks were born.
- **No ordinary data structures.** The native Ports do not keep data in linear arrays, vectors or trees. Their data is organised like a fibrous, neural, almost fungal community: strands that branch, share load and reroute around anything removed.
- **Not a tree, a connectome.** Trace a native Port's data far enough and it never resolves into a tree. There is no root and no clean branching; every path eventually loops back through a few heavily linked hubs. Anyone who knows the mathematics of networks, or how a brain is wired, recognises the shape: dense local clusters joined by a handful of long-range shortcuts, a small-world network with a rich club of hubs. Neuroscientists have a name for the map of how a brain's neurons connect to one another: a **connectome** (pronounced kuh-NEK-tohm, rhyming with genome). The native Ports' data is a connectome.
- **The cascade.** When two or more native Ports run together, each changes how the others behave, and those changes feed back again. Developers who have seen it call it a multi-experience cascade. No two simulated runs give the same result, so the only way to know what nine Ports do together is to run all nine at once.

**At the table:** if a player tries to debug a Port in isolation, let them make the attempt (**Average (8+) Electronics (computers) check, 1D hours, INT**). Success shows the Port quietly rebuilding itself into something simpler as it runs. Failure gives them a working, boring program and the belief that they have understood it. Either way, the Port gives up nothing useful alone.

**Seeing the connectome.** After any successful Electronics (computers) check on a native Port, a traveller can look at the shape of its data. Make an **Average (8+) Science (cybernetics), Science (biology) or Science (physics) check (1D hours, EDU)**; CR22 has no Mathematics speciality, so Science (physics) covers the network mathematics. Someone with medical training can instead make a **Difficult (10+) Medic check (EDU)**, recognising the wiring from neuroanatomy. Success: they see that the data does not resolve to a simple tree but to a connectome, wired like a brain, and can say so to the table. It counts as one success toward the "alive" tally in §A.8.

Lukas "Prof" Corr, with Science (cybernetics) 2, is the natural one to see it first. Anan "Strata" Petrosyan-Wu can get there through Medic.

---

## A.8 — QUANTUM STATES, OR ALIVE?

Once the players understand that the Ports only work together, someone will ask what kind of system behaves like that. There are two serious answers in the 1116 literature, and the players can test both:

- **Quantum computing states.** The cascade is entanglement between Ports, and the substrate is an exotic quantum device.
- **A life form.** The cascade is communication between living parts, and the substrate is alive.

The truth is the second. Let the players work toward it with Science checks on the builds, the cores or the *Cutwater*'s crystal. Each check takes 1D hours and can be attempted once per traveller per speciality.

| Check | What a success shows |
|---|---|
| **Average (8+) Science (physics) check (INT)** | The cascade has none of the decoherence signatures a quantum system should show. It grows *more* coherent the longer it runs, not less. |
| **Seeing the connectome (§A.7)**, by Science (cybernetics), (biology) or (physics), or Medic at Difficult (10+) | The data does not resolve to a tree. It is a connectome: a small-world network of hubs and shortcuts, wired like a brain. |
| **Average (8+) Science (cybernetics) check (EDU)** | The structure is closer to neural tissue than to any computing architecture. It reorganises itself between runs, the way a nervous system rewires. |
| **Difficult (10+) Science (biology) check (INT)** | The branching follows the pattern of a fungal mycelium: growth toward resources, load sharing, and repair around damage. |
| **Difficult (10+) Science (xenology) check (INT)** | It behaves like a community of organisms exchanging signals, consistent with the silicon life reported on Cymbeline (SGK:42–44). |
| **Average (8+) Science (planetology) check (EDU)** | The substrate's circuits follow natural faults in the crystal, etched rather than manufactured, as on Cymbeline (SGK:35–36). |

**Reading the results.** Keep a quiet count of successes for the group.

- **A failed check** leaves that traveller believing in the quantum explanation, and they should be told their reading supports it.
- **Two or more successes:** the group can say with confidence that the Ports are alive, or are the voice of something that is.
- **The payoff:** if the group goes into Act Three having concluded it is alive, they gain DM+1 on the Science (xenology) or Diplomat check to frame an offer in its own terms (Appendix D, §D.5).

**Who is good at this:** Anan "Strata" Petrosyan-Wu (Science (planetology) 2 and (xenology) 1) and Lukas "Prof" Corr (Science (cybernetics) 2). Baltic, if the players can bear to ask him, has Science (cybernetics) 3, and already knows the answer. Baltic, if the players can bear to ask him, has Science (cybernetics) 3, and already knows the answer.

---

## A.9 — SPLASH SCREENS IN ASCII

Each Port's splash screen as a 1090s terminal would draw it. Use them as quick handouts or on a screen at the table. Only Ports III, IV and IX are drawn as handouts in play (§A.1); the other six are here for completeness. Port III and Port IV have an N and a T version; Port IX is the same in every build, the forged Baltic IX included.

**Port I, Listen**

```
+------------------------------------------+
|                                          |
|                  .-----.                 |
|                 /       \                |
|                |  o   o  |               |
|                |    |    |               |
|                |   -|-   |               |
|                 \   |   /                |
|                  '--+--'                 |
|                  ___|___                 |
|                 /   |   \                |
|                                          |
|                    I                     |
+------------------------------------------+
```

**Port II, Carrier**

```
+------------------------------------------+
|                                          |
|                     |                    |
|                    / \                   |
|                   /   \                  |
|                  /  o  \                 |
|                 /  /|\  \                |
|                /   / \   \               |
|               /           \              |
|              /             \             |
|                                          |
|                    II                    |
+------------------------------------------+
```

**Port III, Key, T version** Torvald's way: the key in hand, over a keyboard.

```
+------------------------------------------+
|                                          |
|                   _                      |
|                  (_)                     |
|                __/|\__0-m                |
|                  / \                     |
|           .-----------------.            |
|           | # # # # # # # # |            |
|           '-----------------'            |
|                                          |
|                   III                    |
+------------------------------------------+
```

**Port III, Key, N version** The key on a cord at the neck, both hands free over a mouse and digitising pad.

```
+------------------------------------------+
|                                          |
|                    _                     |
|                   (_)                    |
|                  \/0\/                   |
|                   / \                    |
|            .-----------.  .-.            |
|            |  :     :  |  |o|            |
|            '-----------'  '-'            |
|                                          |
|                   III                    |
+------------------------------------------+
```

**Port IV, Door, T version** The door bricked up.

```
+------------------------------------------+
|                                          |
|                    +--------+            |
|                    |[][][][]|            |
|                    |][][][][|            |
|             o      |[][][][]|            |
|            /|\_    |][][][][|            |
|             |_|    |[][][][]|            |
|            _/ |_   |][][][][|            |
|          __________|________|__          |
|                                          |
|                    IV                    |
+------------------------------------------+
```

**Port IV, Door, N version** The door open.

```
+------------------------------------------+
|                                          |
|                    +--------+            |
|                    |   /    |            |
|                    |  /     |            |
|             o      | |      |            |
|            /|\_    | |      |            |
|             |_|    | |      |            |
|            _/ |_   |  \     |            |
|          __________|___\____|__          |
|                                          |
|                    IV                    |
+------------------------------------------+
```

**Port V, Turn** Drawn with eight spokes; Torvald's has nine.

```
+------------------------------------------+
|                                          |
|                  .-'''-.                 |
|                .'\  |  /'.               |
|               /   \ | /   \              |
|              |-----(o)-----|             |
|               \   / | \   /              |
|                './  |  \.'               |
|                  '-...-'                 |
|                                          |
|                    V                     |
+------------------------------------------+
```

**Port VI, Weigh** One pan empty, the other weighted.

```
+------------------------------------------+
|                                          |
|                     /\                   |
|            ___      ||                   |
|           |   ---___||                   |
|          _|_        ||---___             |
|          \___/      ||      |            |
|                     ||     _|_           |
|                     ||    \_#_/          |
|                  ___||___                |
|                                          |
|                    VI                    |
+------------------------------------------+
```

**Port VII, Yield**

```
+------------------------------------------+
|                                          |
|            o                o            |
|           /|\______________/|\           |
|           / \|            |/ \           |
|              |            |              |
|                                          |
|                   VII                    |
+------------------------------------------+
```

**Port VIII, Witness**

```
+------------------------------------------+
|                                          |
|                .-'''''-.                 |
|              .'  .---.  '.               |
|             <   ( (O) )   >              |
|              '.  '---'  .'               |
|                '-.....-'                 |
|                                          |
|          ______________________          |
|                                          |
|                   VIII                   |
+------------------------------------------+
```

**Port IX, Name** Identical in all three builds.

```
+------------------------------------------+
|                                          |
|       ( )                      o         |
|                                          |
|                                          |
|                    /\                    |
|                   /||\                   |
|                   |><|                   |
|                   |><|                   |
|                   |><|                   |
|                   |><|                   |
|                  /|><|\                  |
|                 / |><| \                 |
|                /__|><|__\                |
|               |   |  |   |               |
|   ____________|___|__|___|____________   |
|                                          |
|                    IX                    |
+------------------------------------------+
```

---

*Last updated: 2026-12-20*
