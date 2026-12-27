# Ultimate Frisbee Mobile

A mobile Ultimate Frisbee game that plays by the real WFDF rules and makes **Spirit of the Game (SOTG)** — the self-officiated fair-play heart of Ultimate — a scored, playable system.

## Status

**Phase 1 — Disc & movement prototype**: playable 1v1 drill on desktop — you throw at the target zone, the AI defender may intercept, and you must catch the AI's passes (tap inside the catch window to secure, or gamble on the auto-catch roll). Rules core: 6 test suites / 79 checks, headless. **Owner playtest pending** (Phase 1 exit gate: "throwing feels good" + flight reads at 60 fps).

Design documents live in `docs/`:

| Doc | What |
|---|---|
| `docs/gdd.md` | Game Design Document: rules with WFDF citations, controls, AI, SOTG system, career, technical |
| `docs/engine-selection.md` | Engine decision: **Godot 4** (with comparison + alternatives) |
| `docs/roadmap.md` | Phases 0–6 with exit gates |

## Repository layout

- `project.godot` — Godot 4.8 project (mobile renderer; orientation undecided, see below).
- `scenes/` — `game/prototype.tscn` (main scene: the 1v1 drill), `match/match.tscn` (Phase 2 stub).
- `scripts/rules/` — deterministic rules core: pure-logic constants cited per WFDF rule (gdd.md §4); unit-testable without rendering (gdd.md §11).
- `tests/` — rules-core test skeleton, runnable headless; no addons.
- `.github/workflows/ci.yml` — CI runs the test skeleton on push/PR (runs once the repo has a remote).
- `docs/` — design documents.

## Reference material

The WFDF rules library and SOTG documentation are **not** versioned here. They live in the parent project folder (`UltimateFrisbeeGame/`), as local reference only. The GDD cites them by document name.

## Getting started

Godot is portable — nothing is installed system-wide. Note: the binaries live inside a folder named `Godot_v4.8-stable_win64.exe` (the zip was extracted into a same-named directory):

- Editor (GUI): `E:\mis programas\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe`
- Headless (CLI): `E:\mis programas\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe`

Open the project by pointing the editor at this folder (`project.godot`), then press F5 — or run the prototype directly:

```
"E:/mis programas/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe" --path .
```

**Controls** (touch on device, mirrored on desktop): move with WASD/arrows or drag on the left half (virtual joystick); swipe on the right half to throw — direction = aim, length = power, curvature = spin; tap during the catch window to secure a catch. UI copy is Spanish (owner decision, gdd §12).

Run the rules-core tests headless (exit code 0 = pass):

```
"E:/mis programas/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

## Owner decisions (gdd.md §12) — resolved 2026-12-27

- **Match length:** Quick 7 (default) + Regulation 15 (career/purist) — both variants.
- **Orientation:** landscape (set in `project.godot`).
- **Language:** Spanish-first (English later if needed).
- **Monetization:** deferred — free for now; decide before Phase 6 (release).