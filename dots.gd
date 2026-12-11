extends Control
# Пунктирная линия-«выводка» между названием и значением.
func _init() -> void:
	custom_minimum_size = Vector2(8, 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var y := size.y * 0.8
	var x := 1.0
	while x < size.x:
		draw_circle(Vector2(x, y), 1.0, Color("1b1611"))
		x += 4.0
