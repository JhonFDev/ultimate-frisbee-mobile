# Ultimate Frisbee Mobile

A mobile Ultimate Frisbee game that plays by the real WFDF rules and makes **Spirit of the Game (SOTG)** — the self-officiated fair-play heart of Ultimate — a scored, playable system.

## Status

**Phase 0 — Foundations** (docs/roadmap.md): Godot 4 scaffold in place with a deterministic rules core and a headless test skeleton. Design documents live in `docs/`:

| Doc | What |
|---|---|
| `docs/gdd.md` | Game Design Document: rules with WFDF citations, controls, AI, SOTG system, career, technical |
| `docs/engine-selection.md` | Engine decision: **Godot 4** (with comparison + alternatives) |
| `docs/roadmap.md` | Phases 0–6 with exit gates |

## Repository layout

- `project.godot` — Godot 4.8 project (mobile renderer; orientation undecided, see below).
- `scenes/` — `main.tscn` (placeholder root), `match/match.tscn` (Phase 1–2 stub).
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

Open the project by pointing the editor at this folder (`project.godot`).

Run the rules-core tests headless (exit code 0 = pass):

```
"E:/mis programas/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

## Owner decisions pending (before Phase 1)

Match-length variant (Quick 7 vs Regulation 15) · orientation (landscape vs portrait) · game language · monetization — see `docs/gdd.md` §12. The scaffold deliberately does not encode any of these: `GOALS_TO_WIN_QUICK`/`GOALS_TO_WIN_REGULATION` both exist and no handheld orientation is set.