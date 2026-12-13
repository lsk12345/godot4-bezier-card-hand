extends Control
## One logical canvas, aspect-fitted to the host viewport.

const VIEW := Vector2(1200, 630)
const INK := Color("f5f6ff")
const MUTED := Color("adb7d0")
const LINE := Color("343951")
const PAPER := Color("10121f")
const BUTTON := Color("21263b")
const GOLD := Color("ffca70")
const ACCENT := Color("c2a1ff")
const TITLE := ["Bézier", "Card Hand"]
const STEPS := ["Fan layout", "Smooth hover lift", "Quadratic arc"]
const Fan := preload("res://addons/bezier_card_hand/card_fan.gd")
const BOX := Rect2(-71, -99, 142, 198)
const LESS := Rect2(50, 478, 48, 44)
const MORE := Rect2(289, 478, 48, 44)
const PRESET := Vector2(1070, 172)

var _count := 7
var _focus := 3
var _drag := false
var _lift := PackedFloat32Array()
var _target := PRESET


func _zoom() -> float:
	return maxf(0.001, minf(size.x / VIEW.x, size.y / VIEW.y))


func _origin() -> Vector2:
	return (size - VIEW * _zoom()) * 0.5


func _pointer() -> Vector2:
	return (get_local_mouse_position() - _origin()) / _zoom()


func _canvas() -> void:
	draw_set_transform(_origin(), 0.0, Vector2.ONE * _zoom())


func _text(at: Vector2, value: String, pixels: int, ink: Color = INK) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, ink)


func _frame(status: String, hint: String) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	_canvas()
	draw_rect(Rect2(390, 0, 810, 630), Color(ACCENT, 0.032))
	for i in range(3):
		var offset := Vector2(49 + i * 9, 62)
		draw_line(offset, offset + Vector2(8, -21), ACCENT, 5.0, true)
	_text(Vector2(96, 60), "Micky", 21)
	_text(Vector2(46, 153), TITLE[0], 54)
	_text(Vector2(46, 211), TITLE[1], 54, ACCENT)
	draw_line(Vector2(50, 251), Vector2(338, 251), LINE, 1.0)
	draw_line(Vector2(65, 302), Vector2(65, 414), LINE, 2.0)
	for i in range(3):
		var y := 302 + 56 * i
		draw_circle(Vector2(65, y), 15, BUTTON)
		_text(Vector2(60, y + 5), str(i + 1), 14, ACCENT)
		_text(Vector2(98, y + 7), STEPS[i], 20)
	_text(Vector2(50, 584), "GODOT 4.3     /     MIT", 15, MUTED)
	draw_circle(Vector2(441, 54), 5, ACCENT)
	_text(Vector2(458, 60), status, 17, ACCENT)
	_text(Vector2(1075, 60), "01   /   03", 16, MUTED)
	draw_line(Vector2(438, 545), Vector2(1152, 545), LINE, 1.0)
	_text(Vector2(438, 585), hint, 19, MUTED)


func _button(box: Rect2, caption: String, enabled := true) -> void:
	var hot := enabled and box.has_point(_pointer())
	draw_rect(box, ACCENT if hot else BUTTON)
	var ink := INK if enabled else MUTED
	_text(box.position + Vector2(15, 29), caption, 17, PAPER if hot else ink)


func _ready() -> void:
	_lift.resize(_count)
	_lift[_focus] = 62.0


func _pose(index: int, lift: float) -> Transform2D:
	var spacing := minf(91.0, 506.0 / maxi(1, _count - 1))
	return Fan.pose(index, _count, Vector2(787, 342), spacing, 63.0, 0.31, lift)


func _pick(point: Vector2) -> int:
	if _focus >= 0 and BOX.has_point(_pose(_focus, _lift[_focus]).inverse() * point):
		return _focus
	for i in range(_count - 1, -1, -1):
		if BOX.has_point(_pose(i, 0.0).inverse() * point):
			return i
	return -1


func _input(event: InputEvent) -> void:
	var point := _pointer()
	if event is InputEventMouseMotion:
		if _drag:
			_target = point
		else:
			_focus = _pick(point)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and (LESS.has_point(point) or MORE.has_point(point)):
			var change := 1 if MORE.has_point(point) else -1
			_count = clampi(_count + change, 1, 11)
			_lift.resize(_count)
			_focus = floori(_count * 0.5)
		else:
			_focus = _pick(point)
			_drag = event.pressed and _focus >= 0
			_target = point if _drag else PRESET
	queue_redraw()


func _process(delta: float) -> void:
	for i in range(_count):
		var goal := 62.0 if i == _focus else 0.0
		if not is_equal_approx(_lift[i], goal):
			_lift[i] = Fan.smooth_lift(_lift[i], goal, delta)
			if absf(_lift[i] - goal) < 0.04:
				_lift[i] = goal
			queue_redraw()


func _draw() -> void:
	_frame("FAN CURVE    /    %02d CARDS" % _count, "Hover a card, then drag from it to move the target.")
	_button(LESS, "−", _count > 1)
	_button(MORE, "+", _count < 11)
	_text(Vector2(154, 507), "%02d cards" % _count, 18)
	for x in range(446, 1150, 32):
		for y in range(99, 515, 32):
			draw_circle(Vector2(x, y), 1.25, LINE)
	for i in range(_count):
		if i != _focus:
			_card(i, false)
	if _focus >= 0:
		_card(_focus, true)
		var start := _pose(_focus, _lift[_focus]) * Vector2(0, -99)
		_curve(start, _target)


func _card(index: int, hot: bool) -> void:
	var pose := _pose(index, _lift[index])
	draw_set_transform(_origin() + pose.origin * _zoom(), pose.get_rotation(), Vector2.ONE * _zoom())
	var face := ACCENT if hot else Color("323058")
	var ink := PAPER if hot else ACCENT
	draw_rect(Rect2(-78, -101, 156, 215), Color("090b19b0"))
	draw_rect(BOX, face)
	draw_rect(BOX, INK if hot else Color("8570b8"), false, 2.0, true)
	draw_rect(BOX.grow(-7), Color(ink, 0.48), false, 1.0, true)
	_text(Vector2(-55, -61), "%02d" % (index + 1), 18, ink)
	draw_arc(Vector2.ZERO, 45, 0.0, TAU, 56, Color(ink, 0.5), 1.4, true)
	for ray in range(24):
		var unit := Vector2.from_angle(ray * TAU / 24.0)
		draw_line(unit * 34, unit * (49 if ray % 3 == 0 else 40), ink, 1.5, true)
	var gem := PackedVector2Array()
	for i in range(8):
		var length := 32.0 if i % 2 == 0 else 10.0
		gem.append(Vector2.from_angle(i * TAU / 8.0) * length)
	draw_colored_polygon(gem, ink)
	draw_circle(Vector2.ZERO, 6, face)
	draw_line(Vector2(-24, 73), Vector2(24, 73), ink, 2.0, true)
	_canvas()


func _curve(start: Vector2, end: Vector2) -> void:
	var bend := minf(160.0, start.distance_to(end) * 0.6)
	var control := (start + end) * 0.5 - Vector2(0, bend)
	var points := Fan.arc(start, control, end)
	if start.distance_to(end) < 2.0:
		return
	draw_polyline(points, Color(GOLD, 0.12), 12.0, true)
	draw_polyline(points, GOLD, 3.0, true)
	for i in range(0, points.size(), 4):
		draw_circle(points[i], 4, GOLD)
	draw_circle(start, 7, PAPER)
	draw_circle(start, 4, GOLD)
	draw_circle(end, 35, Color(GOLD, 0.1))
	draw_arc(end, 23, 0, TAU, 48, GOLD, 2.0, true)
	for i in range(4):
		var axis := Vector2.from_angle(i * PI * 0.5)
		draw_line(end + axis * 17, end + axis * 31, GOLD, 2.0, true)
	draw_circle(end, 7, GOLD)
