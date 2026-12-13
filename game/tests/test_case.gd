class_name TestCase
extends RefCounted
# Base class for tests run by tests/run_tests.gd.

var _errors: Array = []

func fail(msg: String) -> void:
	_errors.append(msg)

func assert_true(cond: bool, msg := "expected true") -> void:
	if not cond:
		fail(msg)

func assert_eq(a, b, msg := "") -> void:
	if a != b:
		fail("%s expected %s == %s" % [msg, str(a), str(b)])
