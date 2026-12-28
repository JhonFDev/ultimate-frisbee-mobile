# Roadmap — Ultimate Frisbee Mobile

Phases with exit gates. Each phase ends with a playable build or a recorded decision. Rule facts and citations live in `gdd.md` §4 and §7.

| Phase | Scope | Exit gate |
|---|---|---|
| **0 — Foundations** (now) | GDD, engine selection (done), Godot 4 scaffold, repo structure, art-style reference, rules-core test skeleton | Project opens in Godot; CI runs the rules-core test skeleton |
| **1 — Disc & movement prototype** | Player movement, swipe throw (aim/power/spin), disc flight (lift/drag/curve), catch timing, gray-box 100×37 m field, 1v1 on a half field | "Throwing feels good" playtest; disc flight reads correctly at 60 fps |
| **2 — Match rules** | Full 7v7 loop: toss, pull + brick, 10 s stall, turnovers, travel/pivot, scoring, change of ends, first to 15 (or Quick 7), check/disc-in, foul-call flow (contest/accepted); teammate + opponent AI v1 | A full match plays start→finish with correct rules; rules-core unit tests pass against the WFDF citations |
| **3 — SOTG system** | In-match event log tagged to the five 2026 dimensions; AI spirit profiles; post-match spirit circle (evaluate → recap → circle → submit); Spirit Captain feedback; spirit score 0–20; reward hooks | Post-match spirit loop feels meaningful in playtest; score demonstrably reflects logged events |
| **4 — Career & progression** | Divisions (Rookie→Elite), tutorial, unlockables, local save, challenges | A 30-minute session loop works: map → match → circle → unlock → next |
| **5 — Polish & juice** | Art pass, audio, animations, UI polish, low-end performance, accessibility (auto-catch option, colorblind modes) | 60 fps on target devices; crash-free session |
| **6 — Release** | Android build first, then iOS; store pages, certification, soft launch, feedback loop | Public build shipped |

**Phase 1 status: COMPLETE (2026-12-27)** — exit gate confirmed by owner playtest rounds 1–2 (throw feel good, flight reads correctly, curves near-real; device-level 60 fps measurement deferred to Phase 5). Tracking and evidence: `odd/tasks/phase-1-disc-movement.md`.

**Post-v1 backlog:** online multiplayer; 5v5 / mixed formats; beach mode (repo has `WFDF-Rules-of-Ultimate-2025-2028-BEACH.pdf`); additional languages; tournaments with SOTG trophies.

**Owner decisions before Phase 1** (from `gdd.md` §12): **resolved 2026-12-27** — Quick 7 default + Regulation 15; landscape; Spanish-first; monetization deferred (decide before Phase 6).