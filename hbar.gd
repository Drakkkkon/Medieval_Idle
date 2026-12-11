extends Control
# Полоска-гравюра: рамка и штриховка вместо заливки.
var value := 0.0
var ink := Color("1b1611")
var alt := false
var paper := Color("d8ccae")

func _init() -> void:
	custom_minimum_size = Vector2(0, 14)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_value(v: float) -> void:
	v = clampf(v, 0.0, 1.0)
	if absf(v - value) > 0.002:
		value = v
		queue_redraw()

func set_alt(a: bool) -> void:
	if a != alt:
		alt = a
		ink = paper if a else Color("1b1611")
		queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, ink, false, 2.0)
	var inner := r.grow(-4.0)
	var w := inner.size.x * value
	if w < 1.0:
		return
	var x0 := inner.position.x
	var y0 := inner.position.y
	var h := inner.size.y
	var x := -h
	while x < w:
		var a := Vector2(x0 + maxf(x, 0.0), y0 + h - maxf(0.0, -x))
		var b := Vector2(x0 + minf(x + h, w), y0 + h - minf(x + h, w) + x)
		# диагональ: от (x, низ) к (x+h, верх), обрезанная по [0, w]
		var xa := maxf(x, 0.0)
		var xb := minf(x + h, w)
		a = Vector2(x0 + xa, y0 + h - (xa - x))
		b = Vector2(x0 + xb, y0 + h - (xb - x))
		draw_line(a, b, ink, 1.6)
		x += 5.0
