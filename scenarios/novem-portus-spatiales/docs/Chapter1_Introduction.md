# TRAVELLER: NOVEM PORTUS SPATIALES
## Chapter 1 — Introduction & Situation

**Setting:** Pankow (Kline subsector) and Schaut (Voyager subsector), Magyar Sector
<span style="color:#c0392b;"><strong>Era:</strong> Imperial Year <strong>1116</strong></span>
**Players:** 6 (fixed pregen roster) | **Duration:** 4 hours | **Structure:** Three Acts
**Player Roles:** The crew of the free trader *Marginalia*, hired as code-forensics couriers
**Inspiration:** An homage to Roman Polanski's *The Ninth Gate* (1999) and the novel it adapts, Arturo Pérez-Reverte's *The Club Dumas* (1993), with the silicon lifeform of Classic Traveller Adventure 13, *Signal GK* (1985).

---

> *"There is nothing so reliable as a crew whose loyalty has been properly invoiced."*
> — Dr. Anselm Baltic, on signing the charter

Three copies of one old program. A patron who pays well but stays very hands on. Custodians who die a day after the travellers leave. And at the end of the route, a dry, poisoned world where the thing the program was copied from has been waiting, and remembering, for a quarter of a century.

---

## 1.1 — CONVENTION SCENARIO LISTING

**Title:** Traveller: Novem portus spatiales

**Description** *(468 characters)*
> A famous researcher hires your free trader to compare three surviving copies of a survey-era control program, each held on a different world in Magyar sector. The pay is superb. Then the custodians start dying behind you, the copies stop matching in ways no bug explains, and your patron stops being your patron. The trail ends on Schaut, a dry and poisoned world where something has been listening for twenty-five years. A mystery of code, betrayal and first contact.

---

## 1.2 — THE SETUP

It is **1116**. On **Pankow** (2518), the one first-class starport in this corner of Magyar, the crew of the *Marginalia* is hired by **Dr. Anselm Baltic**, a celebrated specialist in legacy computing.

Thousands of programs called **Torvald Builds** circulate in Magyar: forks of a nine-Port control program written around 1090 by a survey scientist, Dr. Ilse Torvald, who died in a laboratory fire in 1094. Nearly all of them are junk. Baltic owns one of three known copies of the original fork, which developers call **the Big Splash**. He believes two of the three copies are corrupt, and he does not know whether his is the running, best version.

The commission:

1. Carry the **Baltic build**, Baltic's own copy, on a sealed portable core.
2. Visit the other two custodians, both in the Pankow system, and compare their builds against it, Port by Port. Both are air-gapped; no copies exist on any network.
3. Report which build is genuine, and acquire it if it can be acquired.

He pays Cr20,000 a head on signing, the same again on completion, and all port fees and fuel. The completion fee can rise at dinner (§4.1) and double at Kell (§4.5); the score sheet in Appendix G works out the totals.

---

## 1.3 — THE TRUTH

**The builds are not software.** In 1090 Torvald found that the crystalline flats of **Schaut** (2418) were alive: a single, planet-spanning silicon intelligence, kin to the natural chips of Cymbeline (Appendix D). She recorded its signalling and transcribed it as nine logic Ports. Run together, they are a **handshake**: the sequence by which one part of the mind greets another.

**Her employer mined it anyway.** *Ostrander Lithic*, the company that governs both Pankow and Schaut, has spent twenty-five years quarrying the flats and selling the product as premium processor substrate. Every cut was made into something that could feel it.

**And then moved it across the border.** Pankow is Imperial and always has been. Schaut was Imperial too, until 1112, when *Ostrander Lithic* and several other corporations began tilting its trade toward the Solomani Confederation, and then pressed its company government to follow. Schaut now answers to the Confederation. The switch put the dig beyond the reach of Imperial law, and of the Scout Service, whose Exploration branch makes contact with newly found sophonts and sometimes interdicts their worlds (TI:39).

**Torvald hid the handshake.** She built three copies and scattered the nine true ("native") Ports across them, three to a copy, filling the gaps with her own imitations. Then she forged one more: the ninth Port in the copy she kept herself is a convincing fake. The real ninth never left Schaut.

**Three authors, one of them not human.** Every Port carries a ref hash ID naming its author, and the registry lists all of them as Torvald under three *registered* identities: male, female and neuter. Torvald used the two human identities on her imitation Ports. The neuter identity is on every native Port, and it is the Lattice, signing in the only name it knew. The players spend two acts reading its handwriting before they meet it.

**The Big Splash.** Developers who know of the original fork call it the Big Splash, and most think the name is a joke about the 1090s' resurgent software fashion for splash screens. It isn't. It names what happens on Schaut when the nine are run together. Appendix A has the full detail.

**All three sets of hardware contain pieces of it.** The machines the builds run on use Schaut-grade chips. Those chips have been reaching for each other for decades, which is why the three builds have drifted apart.

**Baltic knows most of this.** He believes that whoever completes the handshake will be answered by a mind older than the Imperium, and he believes he alone deserves to be. He does not know about the forgery.

---

## 1.4 — DEFINITIONS

Terms invented for this scenario, in the order the players will meet them.

| Term | Meaning |
|---|---|
| ***Ostrander Lithic*** | The corporation that governs Pankow and Schaut, quarries the crystal and sells it as Schaut-grade substrate (Appendix H). |
| **Schaut-grade** | Processor substrate cut from Schaut's white crystal flats by *Ostrander Lithic* and finished into chips in the Pankow yards. The trade sells it as premium, the expensive kind. Nobody outside the company knows that every Schaut-grade chip is a living piece of the Lattice, still faintly awake and faintly connected to the rest of it, wherever it ends up. The builds run on it, and on Schaut the Lattice can reach any device that contains it (Appendix D, §D.4). |
| **Build** | One complete copy of Torvald's nine-Port control program together with the hardware it runs on: nine Schaut-grade boards, one per Port, kept powered. A build is a running machine, not a file (Appendix A, §A.1). |
| **Torvald Builds** | Thousands of forks of a nine-Port program Dr. Ilse Torvald wrote around 1090. Nearly all of them are junk. |
| **The Big Splash** | Developers' name for the original fork: Torvald's 1094 release, minor version 45, named **For an Angel** and known affectionately as ".45". Those who know it count it an **e-werk**, a total work: a manifesto of digital technology that is also philosophy, literature, music and computer science (Appendix A, §A.1). Three copies exist, all in the Pankow system. Most take the name for a joke about splash screens. |
| **Port** | One of the nine pieces of a build, I to IX. Capital P; a starport is always called a starport. |
| **Native (N) and imitation (T) Ports** | Native Ports are transcriptions of the Lattice's own signal. Imitations are Torvald's own code, written to fill the gaps. Each build holds three native Ports (Appendix A). |
| **Ref hash ID** | The author stamp in every Port header and every commit. The registry shows three registered identities for Torvald, male, female and neuter; the neuter one is the Lattice. |
| **Merkle tree** | A fingerprint of a build's committed code: one hash per Port, combined up to a single root hash. Matching roots mean identical code; comparing branches shows which Ports differ. It covers committed code only, never the running program (Appendix A, §A.1). |
| **Running build** | A build that has run without a break since 1094. It has drifted far from its committed code and exists only while its Schaut-grade hardware keeps power (Appendix A, §A.2). |
| **The Lattice, the Glass** | The silicon intelligence that is Schaut's crystal flats. Staff call the ground the Glass (Appendix D). |
| **Regard** | The 0 to 9 track of what the Lattice decides about the travellers in Act Three, which sets the ending (Appendix D, §D.5). |

---

## 1.5 — DR. BALTIC'S THREE ACTS

| Act | Baltic is... | What he does | What the travellers see |
|---|---|---|---|
| One | **Patron** | Hires them, hands over his build, and keeps his yacht close enough to turn up wherever they go. | A generous, funny, learned man. He asks for progress a little too often. |
| Two | **Rival** | Once they prove each build holds three native Ports, he strips the sites behind them, takes back his build and voids the charter. | Dead custodians, gutted archives, and the knowledge that they did his finding for him. |
| Three | **Distraught** | Runs the handshake on Schaut with eight true Ports and one forgery. It works, and it is not what he wanted. | A broken man, a waking world, and a decision that is now theirs. |

Full statistics and playing notes are in Chapter 3.

---

## 1.6 — STRUCTURE AND TIMING

| Segment | Content | Table time |
|---|---|---|
| Opening | Pregens, the charter dinner on Pankow | 20 min |
| Act One | The ore hauler; the station on Kell; the first comparison | 60 min |
| Act Two | Renke's murder; the vault at Tessel House; the betrayal; the Recension; the jump | 80 min |
| Act Three | Schaut: the tower, the Glass, Baltic, the ninth Port | 65 min |
| Close | Epilogue and consequences | 15 min |

**If time runs short:** cut the Recension scene (§5.5) and have Baltic take the stolen build directly.

---

## 1.7 — THE GROUND AT A GLANCE

Acts One and Two take place inside the **Pankow system**. Moving between sites takes hours and is played as a scene cut, with no piloting or astrogation rolls. The scenario has **one jump**: Pankow to Schaut, one parsec, at the end of Act Two.

![Voyager and Kline subsectors, Magyar, 1116: Schaut and the worlds around it](img/voyager-route-map.webp)

*Schaut (Voyager 2418) and its neighbours, Imperial year 1116. Pankow (Kline 2518) is one parsec to trailing, across the subsector border.*

| Site | Where | What happens there |
|---|---|---|
| Pankow Highport | Orbit | The charter dinner; the ore hauler; Renke's office; the Recension |
| Outstation 3 | Kell, Pankow's moon, a few hours out | Fenn and the Kell build |
| Tessel House | Pankow Downport | Dame Kesh, the Tessel build, and the flooded vault |
| Glasshouse Station | Schaut, after one jump | Act Three |

World data is in Appendix B; ships are in Appendix C.

---

*Last updated: 2026-12-18*
