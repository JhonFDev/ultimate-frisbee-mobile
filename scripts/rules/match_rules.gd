extends RefCounted
## Match-level rules constants — WFDF Rules of Ultimate 2025–2028.
## Deterministic pure logic: no Node, no rendering, unit-testable headless
## (docs/gdd.md §11). Each constant cites its source in docs/gdd.md §4.

## Stall count: 10 seconds; disc still in hand at "ten" → turnover — Basic Rules.
const STALL_COUNT_SECONDS := 10.0

## Players on the field: max 7, min 5 per point — Rules §5.1.
const TEAM_SIZE_ON_FIELD := 7
const TEAM_MIN_PLAYERS := 5

## Regulation match: first team to 15 goals wins — Basic Rules.
const GOALS_TO_WIN_REGULATION := 15

## Arcade variant: first to 7 (docs/gdd.md §4; owner decision pending, §12).
const GOALS_TO_WIN_QUICK := 7

## Time cap 100 minutes; halftime usually 7 min at that cap — Basic Rules; Annotations.
const TIME_CAP_MINUTES := 100.0
const HALFTIME_MINUTES := 7.0

## Disc space = one disc diameter — Basic Rules.
const MARKING_DISTANCE_DISC_DIAMETERS := 1.0

## Double team: a second defender within 3 m of the thrower is a violation
## — Rules §18.1.1.5.
const DOUBLE_TEAM_RADIUS_M := 3.0

## Match phase skeleton — transitions are implemented in Phase 2
## (docs/roadmap.md). Order reflects the core loop in docs/gdd.md §3.
enum MatchPhase { TOSS, PULL, POINT_LIVE, GOAL_SCORED, HALFTIME, MATCH_END }