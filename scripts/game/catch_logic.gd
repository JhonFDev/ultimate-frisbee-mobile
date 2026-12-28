extends RefCounted
## Catch resolution (docs/gdd.md §5): a tap inside the catch window secures
## the disc; otherwise auto-catch rolls a fumble chance by difficulty
## (accessibility-friendly: auto-catch is the default path).
## Pure + deterministic given an injected RandomNumberGenerator (gdd §11).

## Seconds after the disc enters catch range during which a tap secures it.
const CATCH_WINDOW_S := 0.35
## Fumble chance per difficulty on the auto-catch path.
const DROP_CHANCE := {
	"easy": 0.25,
	"normal": 0.12,
	"hard": 0.05,
}
const DEFAULT_DIFFICULTY := "normal"

## tapped_in_window: true when the player tapped within CATCH_WINDOW_S of the
## disc entering catch range. Returns {"caught": bool, "reason": String};
## reason is "secure" (tap), "auto" (clean auto-catch) or "fumble" (dropped).
static func resolve(difficulty: String, tapped_in_window: bool, rng: RandomNumberGenerator) -> Dictionary:
	if tapped_in_window:
		return {"caught": true, "reason": "secure"}
	var chance: float = DROP_CHANCE.get(difficulty, DROP_CHANCE[DEFAULT_DIFFICULTY])
	var fumble := rng.randf() < chance
	return {"caught": not fumble, "reason": "fumble" if fumble else "auto"}