extends "res://autoload/population_model.gd"

var draw_calls := 0
var sequence_calls := 0


func _draw_u(_port_id: String, _day: int, _res_id: String, _purpose: String, _draw_seq: int) -> float:
	draw_calls += 1
	return 0.5


func _next_draw_seq(_purpose: String) -> int:
	sequence_calls += 1
	return 0
