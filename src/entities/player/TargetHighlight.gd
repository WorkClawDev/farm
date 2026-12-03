extends Node2D
class_name TargetHighlight

## Hollow cell marker. Position comes from the same origin + coord * spacing
## formula the tool uses, so the box sits on the cell Space will hit.
var _spacing: float = 64.0

func _init() -> void:
	z_index = 50

static func cell_center(origin: Vector2, spacing: float, coord: Vector2i) -> Vector2:
	return origin + Vector2(coord) * spacing

func show_cell(center: Vector2, spacing: float) -> void:
	global_position = center
	_spacing = spacing
	visible = true
	queue_redraw()

func hide_cell() -> void:
	visible = false

func _draw() -> void:
	var size := _spacing - 8.0
	var inner := Rect2(-size * 0.5, -size * 0.5, size, size)
	draw_rect(inner, Color(1.0, 0.95, 0.4, 0.9), false, 3.0)
	var outer_size := size + 8.0
	var outer := Rect2(-outer_size * 0.5, -outer_size * 0.5, outer_size, outer_size)
	draw_rect(outer, Color(0, 0, 0, 0.35), false, 3.0)
