extends RefCounted
## Field geometry — WFDF Rules of Ultimate 2025–2028.
## Deterministic pure logic: no Node, no rendering, unit-testable headless
## (docs/gdd.md §11). Each constant cites its source in docs/gdd.md §4.

## Total playing field: 100 m × 37 m — Annotations §2.1.
const FIELD_LENGTH_M := 100.0
const FIELD_WIDTH_M := 37.0

## End zones 18 m deep; central zone 64 m; goal lines are part of the
## central zone — Annotations §2.1; Rules §2.1–2.4.
const END_ZONE_DEPTH_M := 18.0
const CENTRAL_ZONE_LENGTH_M := 64.0

## Brick mark: end-zone length (18 m) from each goal line, midway between
## the sidelines — Rules §2.5.
const BRICK_MARK_FROM_GOAL_LINE_M := 18.0
const BRICK_MARK_FROM_SIDELINE_M := FIELD_WIDTH_M / 2.0

## Perimeter lines are out of play; line widths 75–120 mm (stylized but
## proportional in-game) — Annotations §2.1; Basic Rules.
const MIN_LINE_WIDTH_MM := 75.0
const MAX_LINE_WIDTH_MM := 120.0