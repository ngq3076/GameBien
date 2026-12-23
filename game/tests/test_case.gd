class_name TestCase
extends RefCounted
## Khung cho một file test. Hàm test_* phải trả về true ở dòng cuối.

var passed := 0
var problems := PackedStringArray()


func equal(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		problems.append("%s phải là %s, đang là %s" % [label, expected, actual])


func near(actual: float, expected: float, slack: float, label: String) -> void:
	if absf(actual - expected) <= slack:
		passed += 1
	else:
		problems.append("%s phải quanh %s (lệch tối đa %s), đang là %s" % [label, expected, slack, actual])


func ok(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		problems.append(label)
