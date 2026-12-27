extends RefCounted
## Minimal test harness for the rules-core test skeleton (docs/roadmap.md
## Phase 0 gate). No addons: keeps the project dependency-free until the
## team decides on a full test framework.

var _failures: Array[String] = []
var _checks := 0

func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(message)

func eq(got: Variant, expected: Variant, what: String) -> void:
	check(got == expected, "%s: expected %s, got %s" % [what, expected, got])

func near(got: float, expected: float, what: String, epsilon := 0.0001) -> void:
	check(absf(got - expected) <= epsilon, "%s: expected %f, got %f" % [what, expected, got])

## Prints the suite result. Returns true when the suite passed.
func finish(suite: String) -> bool:
	if _failures.is_empty():
		print("PASS %s (%d checks)" % [suite, _checks])
		return true
	print("FAIL %s (%d checks, %d failed)" % [suite, _checks, _failures.size()])
	for failure in _failures:
		print("  - %s" % failure)
	return false