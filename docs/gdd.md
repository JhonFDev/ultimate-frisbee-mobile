# Ultimate Frisbee Mobile — Game Design Document (GDD)

Status: draft v1 for owner review · Engine: see `engine-selection.md` · Phases: see `roadmap.md`

Source of truth for all rule facts: the WFDF reference library in the parent project folder (`UltimateFrisbeeGame/`, the parent of this game folder) — cited per rule in §4; not versioned in this game repo.

## 1. Vision

A mobile Ultimate Frisbee game that plays by the real WFDF rules and makes Spirit of the Game — the self-officiated fair-play heart of Ultimate — a playable, scored system instead of flavor text.

**Pillars**

1. **Fiel a WFDF.** Matches follow the real 2025–2028 rules: pull, 10-second stall, turnovers, travel/pivot, disc space, foul calls and check. The rulebook in this repo is the source of truth (citations throughout §4).
2. **El SOTG se juega.** After every match, both teams score each other on the official 2026 Spirit dimensions. Spirit events happen during play (AI fouls, fair calls, good communication) and the post-match score is derived from logged behavior. Fair play earns rewards.
3. **Un toque y a volar.** Mobile-first: one thumb to move, swipe to throw, short matches, runs on low-end devices.

## 2. Scope (v1) — locked with the project owner

- **Format:** 2D top-down arcade.
- **Modes:** solo vs AI (career + quick match). No online, no backend in v1.
- **SOTG:** central system (in-match events, post-match spirit scoring, rewards).
- **Team format:** 7-on-7 (WFDF standard: max 7, min 5 players per point — Rules §5.1).
- **Platforms:** Android + iOS.

**Non-goals for v1:** online multiplayer, 3D, beach variant, licensed teams/players.

## 3. Core loop

- **Match loop:** toss → pull → possession → pass/run/throw → goal or turnover → change of ends → next pull → first to 15 → halftime → second half → match end.
- **Post-match loop:** stats → spirit circle (evaluate → recap → circle → submit) → spirit score 0–20 → rewards → career progress.
- **Session loop:** career map → match (5–15 min) → spirit circle → unlock → next match.

## 4. Match rules (WFDF-faithful)

| Rule | Implementation | Source |
|---|---|---|
| Field | 100 m × 37 m; central zone 64 m; end zones 18 m deep; perimeter lines out of play; goal lines part of the central zone | Annotations §2.1; Rules §2.1–2.4 |
| Brick mark | 18 m from each goal line (distance equal to end-zone length), midway between sidelines | Rules §2.5 |
| Teams | 7 per side on the field (max 7 / min 5); each team designates a captain and a Spirit Captain | Rules §5.1–5.2 |
| Pull | Thrown from the goal line; all players stay in their end zone until release; after release everyone may move; defense may not touch the disc until an offensive player contacts it or it hits the ground | Rules §7 (Basic) |
| First pull | Toss decides which team pulls first | Basic Rules |
| Pull out of bounds | Thrower chooses brick mark closest to defending end zone, or spot where disc went out (central zone); must signal "brick" (arm fully extended) before picking up the disc | Rules §7.12 |
| Pull offside | Offense lets the disc hit the ground untouched, resumes as if brick called; no check | Rules §7.5.2 |
| After a goal | Scoring team stays in that end zone, throws the pull, becomes defense; teams change direction of attack | Basic Rules |
| Stall count | 10 seconds; marker counts aloud at 1-second intervals; disc still in hand at "ten" → turnover | Basic Rules |
| Marking distance | Disc space = one disc diameter; no double team (second defender within 3 m of thrower is a violation) | Basic Rules; Rules §18.1.1.5 |
| Travel | No running with the disc; after catching while moving, stop as quickly as possible; pivot with one foot planted | Basic Rules |
| Turnovers | Dropped pass, caught out of bounds, intercepted, knocked down, stall violation, hand-off without a throw, thrower catches own throw untouched, dropped pull catch | Basic Rules |
| Resume after turnover | In-bounds turnover: play resumes at the spot where the disc was caught or stopped | Basic Rules |
| Out of bounds | Disc out = turnover regardless of who last touched; play resumes where it left. Disc may fly out and return in-bounds if it touches nothing out and is caught inside. Jump catch: first contact must be in. Momentum out after a catch: return to the spot where you left the field | Basic Rules |
| Fouls | Non-contact sport; contact that is dangerous or affects the outcome is a Foul | Basic Rules |
| Strip/block | Marker may not hit or grab the disc out of the thrower's hand; may block the disc after it is thrown | Basic Rules |
| Simultaneous catch | Offensive player gets possession | Basic Rules |
| Picks | No shepherds, picks or screens | Basic Rules |
| Foul call | Call "foul": if disc is in the air, play continues until possession; if offense keeps possession play may continue, otherwise play stops. Discuss → "contest" (disc returns to previous thrower) or "accepted" (offense possession). Resume with a check: marker touches the disc in the thrower's hand and calls "disc in" | Basic Rules |
| Scoring | Catch in the end zone being attacked; in the air, first contact must be in; foot on the goal line is not a goal | Basic Rules |
| Game length | First team to 15 goals wins; time cap 100 minutes (variable by level); halftime usually 7 min at that cap | Basic Rules; Annotations |
| Substitutions | Unlimited after a goal before the pull is signaled; during a point only for injury (other team may also substitute) | Rules §5.3; Basic Rules |

**Arcade adaptations (flagged deviations, owner to confirm):**

- *Match length:* a full first-to-15 match is long for a mobile session. Proposal: **Quick match** (first to 7) as the default and **Regulation match** (first to 15) for career/purist play — both labeled as variants of the same rules. (Open question §12.)
- Stall count is diegetic: audible count + UI ring around the thrower.
- No injury stoppage simulation in v1; between-point substitutions are automatic.

## 5. Controls (2D top-down, mobile)

- You control **one athlete at a time**: the disc carrier on offense; on defense, auto-switch to the defender nearest the disc (tap to switch manually).
- **Move:** left virtual joystick (drag anywhere on the left half also works).
- **Throw (you have the disc):** swipe from the thrower toward the target — direction = aim, length = power; swipe curvature = spin (curve). Three quick-pass buttons auto-target the most open teammates (backhand/forehand chosen automatically by angle).
- **Pivot:** while holding the disc the joystick pivots (rules forbid running — traveling is enforced and the AI may call it).
- **Offense without disc:** joystick to move and get open; "Call for pass" button shows an indicator on the best-open teammate.
- **Defense:** joystick; tap/hold to jump and block the disc after the throw (legal per Basic Rules); "Foul?" button to call a foul when illegally marked (contact, disc-space violation).
- **Catch:** timing tap to secure (skill) or auto-catch with fumble chance by difficulty (accessibility toggle).
- **Call flow:** when you call a foul, a short dialog resolves it — the AI contests or accepts based on its fairness profile; a contest returns the disc to the previous thrower, implemented per the rules above.

## 6. AI

- **Teammates:** spacing/stack positioning, willingness to get open, catch skill and drop chance by rating.
- **Opponents:** mark with disc-space discipline (low-fairness AI violates → logged event), interception reads, post-throw blocks, fouls driven by spirit profile.
- **Spirit profiles:** each AI team carries hidden 0–4 tendencies across the five 2026 Spirit dimensions that drive in-match events. The post-match score is **derived from logged events**, never random. Profiles vary by career tier (elite teams: high fairness, few fouls; rough amateur teams: more contact fouls).

## 7. SOTG system (the differentiator)

Based on the WFDF **Spirit Scoring Starter Guide v1.1 (2026)** in this repo (`Spirit Scoring/eng WFDF - ULTIMATE - Spirit Scoring - Examples and Starter Guide - Mobile v1.1 (2026).pdf`).

- **Five dimensions, each scored 0–4** (Bad / Not so Good / Normal (Good) / Very Good / Excellent), **total 0–20 per team per match**:
  1. **Play by the Rules** — rules knowledge and use
  2. **Play Safely** — fouls and body contact
  3. **Play Nicely** — self-control and attitude
  4. **Play Fairly** — fair-mindedness
  5. **Play Together** — communication
- **In-match event log:** travels, fouls, disc-space violations, unjust/retaliatory calls, attitude events, communication moments (hand signals, helping a teammate) — each tagged to a dimension.
- **Post-match spirit circle** (condensed 7-step flow from the guide): your team evaluates the opponent (you pick 0–4 per dimension; the guide's example language is helper text) → recap (tally + key points) → the AI Spirit Captain evaluates your team (shows their scores and comments) → joint circle (short, respectful feedback) → submit.
- **Spirit Captain:** an NPC mentor per team (Rules §5.2 requires one); gives pre/post-match hints and handles sensitive "follow-up".
- **Consequences:** spirit score gates career rewards (disc skins, jerseys, field themes); consistent high spirit unlocks the Spirit Captain tutorial chapter; AI remembers your reputation (opponents mark you more fairly). Positive-leaning design: rewards for fair play, not punishment.
- **Key principles surfaced in the UI:** evaluate behavior, not emotions; each dimension independently; each situation counted only once unless egregious; keep discussions short.
- **History flavor for the tutorial:** the 2010 system cut criteria from 8 to 5 and set the 0–4 / 0–20 scale (`Articles & Resources/Nuevo sistema de puntuación del Espíritu del Juego.pdf`); the 2026 guide is the current system.

## 8. Career and progression

- **Divisions:** Rookie → Amateur → Competitive → Elite (4 tiers, 6–8 matches each, alternating home/away).
- **Tutorial:** learns rules and SOTG through played moments (pull, stall, travel, call).
- **Unlockables:** disc designs, team jerseys, field themes (grass now; sand hints at the future beach mode), spirit-circle cosmetics.
- **Challenges (optional, offline):** e.g. "score 3 goals without traveling".

## 9. Screens / UI map

Main menu → Career map → Match setup → Match HUD (score, stall ring, spirit meter, call button) → Pause → Post-match (stats → spirit circle → rewards) → Collection → Settings. Landscape orientation proposed (field visibility) — open question §12.

## 10. Art and audio direction

- Vibrant, readable top-down 2D; high-contrast field markings (line widths 75–120 mm per Annotations §2.1 → stylized but proportional); disc with spin animation and trail; player sprites with run/pass/catch/block animations; juicy feedback (catch pop, goal flash, crowd murmur).
- Audio: upbeat casual soundtrack; diegetic stall count; call cues; crowd.

## 11. Technical

- **Engine:** Godot 4 (rationale and comparison in `engine-selection.md`).
- **Architecture:** scene-based (Menu, Career, Match). The match is a **deterministic rules core** (pure logic, unit-testable without rendering) plus a presentation layer. Disc flight is a scripted projectile (lift/drag/spin curve), not a rigid body.
- **Save:** local JSON (career, unlocks, spirit history).
- **Performance target:** 60 fps on mid-range 2020-era devices; < 150 MB install.
- **Testing:** rules core unit-tested against the WFDF citations in §4 (stall = 10 s, field = 100×37 m, first to 15, brick = 18 m, etc.).

## 12. Risks and open questions (owner)

- **Decided (2026-12-27, owner):** match length → **both variants: Quick 7 default + Regulation 15** (career/purist play); orientation → **landscape**; game language → **Spanish-first** (English later if needed); monetization → **deferred** (free for now; decide before Phase 6 release).
- **Open:** beach mode timing (library has `WFDF-Rules-of-Ultimate-2025-2028-BEACH.pdf`).
- **Risks:** mobile throw-feel tuning (Phase 1 gate); AI fairness readability (players must understand why the AI fouls or doesn't); spirit-circle UI length (keep under ~60 s); performance with 14 athletes + disc on low-end devices.

## 13. Source documents (reference library)

The WFDF reference library is **not** versioned in this game repo; it lives in the parent project folder (`UltimateFrisbeeGame/`, the parent of this game folder). Documents cited by this GDD:

- `WFDF-Rules-of-Ultimate-2025-2028-Basic-Version.pdf` — rules backbone
- `WFDF-Rules-of-Ultimate-2025-2028.pdf` + `WFDF-Rules-of-Ultimate-2025-2028-Official-Annotations.pdf` — field dimensions (§2.1)
- `Spirit Scoring/eng WFDF - ULTIMATE - Spirit Scoring - Examples and Starter Guide - Mobile v1.1 (2026).pdf` — SOTG system
- `Articles & Resources/Nuevo sistema de puntuación del Espíritu del Juego.pdf` — 2010 system history
- `WFDF-Rules-of-Ultimate-2025-2028-BEACH.pdf` — future beach mode