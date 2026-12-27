# Phase 1 — Disc & movement prototype

Godot 4 prototype for roadmap Phase 1: player movement, swipe throw (aim/power/spin), scripted disc flight, catch timing, gray-box 100×37 m field, 1v1 on a half field. Owner §12 decisions are recorded (Quick 7 + Regulation 15, landscape, Spanish-first, monetization deferred).

## Specs

S1 (user, roadmap Phase 1 verbatim): "Player movement, swipe throw (aim/power/spin), disc flight (lift/drag/curve), catch timing, gray-box 100×37 m field, 1v1 on a half field"
S2 (user, roadmap exit gate verbatim): "\"Throwing feels good\" playtest; disc flight reads correctly at 60 fps"
S3 (owner decisions, gdd.md §12, 2026-12-27 questionnaire answers): "Ambas: Quick 7 default + Regulation 15"; "Horizontal (landscape) — recomendado"; "Español primero"; "Gratis por ahora (decidir luego)"
S4 (gdd.md §5 controls, Phase 1 subset): one athlete controlled at a time; move = left virtual joystick (drag anywhere on the left half); throw = swipe from the thrower toward the target — direction = aim, length = power, curvature = spin; catch = timing tap to secure or auto-catch with fumble chance by difficulty.
S5 (gdd.md §11): "Disc flight is a scripted projectile (lift/drag/spin curve), not a rigid body"; the rules core is deterministic and unit-testable without rendering.

## Design notes (agent-owned, Phase 1 scope decisions)

- 1v1 drill: player thrower vs one AI defender on a half field. The player throws toward a target zone; the defender may intercept. On a turnover the AI passes toward a spot near the player, who must catch it. A catch inside the end zone scores the point.
- Travel/pivot enforcement, quick-pass buttons, call-for-pass and the foul dialog are Phase 2 (roadmap line 2), not Phase 1.
- UI copy in Spanish (owner: Spanish-first). Code and comments in English.
- Keyboard + mouse mirror touch for desktop testing (WASD/arrows, drag = swipe, click = catch tap).

## Tasks

T1 (S1, inline): Gray-box field scene drawn from field.gd constants (100×37 m, end zones, goal lines, brick marks) + landscape camera rig. commit: a254e99
T2 (S1, S5, inline): Deterministic disc-flight model + player-movement step (pure GDScript) — test-first; headless unit tests run in CI. commit: ee3110c
T3 (S1, S4, inline): Player node + input: virtual joystick (touch), keyboard mirror, swipe-throw with aim/power/spin indicator. commit: 07412d0
T4 (S1, S4, inline): Disc scene (flight visuals, trail, spin) + catch timing (auto-catch fumble chance by difficulty + tap-secure window). commit: 5c2b9aa
T5 (S1, inline): 1v1 drill: AI defender (mark/intercept), point scoring, possession reset; Spanish HUD. commit: 4bec569
T6 (S2, owner): Playtest build — owner verifies throw feel + 60 fps flight readability on device. commit: n/a (gate)

## Log

L1 (2026-12-27, user verbatim): "listo parcero, arraquemos de una vez e ave maria pues ome! que el camino es largo y culebrero" → begin Phase 1. Owner answered the four §12 questions (S3) in the questionnaire before Phase 1 start.
L2 (2026-12-27): gentle-ai-worker for T1+T2 was interrupted by infrastructure failure ("parent process terminated while task was in flight") after writing all files; its RED-phase evidence was lost with the process. Parent verified the delivered state directly: full suite GREEN — 4 suites, 47 checks (field 10, match_rules 12, disc_flight 15, player_movement 10), exit 0. Commits: a254e99 (T1), ee3110c (T2), 4fbad08 (chore: Godot Editor MCP addon + plugin enable). T3–T5 continue inline (subagent runtime unavailable this session: explorer model-config timeout + worker interruption).
L3 (2026-12-27): Phase 1 implementation complete. T3 throw parser TDD (RED: 12 stub failures → GREEN: 22 checks); T4 catch logic TDD (RED: 4 stub failures → GREEN: 10 checks) + disc visuals (trail, spin marker, altitude shadow); T5 drill orchestrator (player throw → defender intercept roll 0.35 → AI pass with lead → catch window 0.35 s tap-secure / auto fumble by difficulty), Spanish HUD, target zone, main scene switched to scenes/game/prototype.tscn, Phase 0 placeholder removed. Verification: 6 suites / 79 checks green (exit 0); headless scene smoke 180 frames clean. Gotchas hit: GDScript 2 rejects `:=` inference from Dictionary member access (annotate `float`); literal `%` in format strings needs `%%`; `theme_override_font_sizes/font_size` is .tscn-only (use `add_theme_font_size_override`); `class_name` types need an editor `--import` to refresh the global class cache; `get_viewport_rect()` is Control-only (use `get_viewport().get_visible_rect()`). Remaining: T6 owner playtest (Phase 1 gate).
L4 (2026-12-27): Owner playtest round 1 — throw feel good but too linear and a bit slow; field off-center with uneven gray margins; a stray white bar (brick-mark ticks at x=±14, visible left-of-center under the old half-field camera) confused the read; goals scored without clear feedback; 60 fps not self-measurable (looked fluid). Fixes: camera recentered on the whole field with symmetric margins; brick ticks deferred to Phase 2 (field.gd constants stay tested); line colors unified white; HUD gained a big ¡GOL! flash + score pulse + FPS counter (top-right); target radius 2.5→3.0 m; flight tuning DRAG 0.010→0.008, LIFT 0.56→0.62, CURVE 0.22→0.30, SPIN_DECAY 0.25→0.20, speed band 10–26→12–31 m/s, MIN_POWER 0.35→0.42. Suite still 79/79 green; scene smoke clean. Awaiting playtest round 2. MCP front: registration verified intact; Gentle Shell full app restart required (this session's tool list predates the registration; restarting the Godot editor alone does not load MCP servers).