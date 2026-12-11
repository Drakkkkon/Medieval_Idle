extends Control
# Столбики-гравюра: рамка и штриховка.
var vals: Array = []
var ink := Color("1b1611")

func _init() -> void:
	custom_minimum_size = Vector2(0, 110)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_vals(v: Array) -> void:
	vals = v
	queue_redraw()

func _draw() -> void:
	var n := vals.size()
	if n == 0:
		return
	var mx := 1.0
	for v in vals:
		mx = maxf(mx, float(v))
	var gap := 8.0
	var bw := (size.x - gap * (n + 1)) / float(n)
	for i in n:
		var h := (size.y - 6.0) * float(vals[i]) / mx
		var x := gap + i * (bw + gap)
		var r := Rect2(x, size.y - h, bw, maxf(h, 2.0))
		draw_rect(r, ink, false, 2.0)
		var lx := r.position.x + 4.0
		while lx < r.end.x - 2.0:
			draw_line(Vector2(lx, r.position.y + 3.0), Vector2(lx, r.end.y - 2.0), ink, 1.5)
			lx += 4.0
