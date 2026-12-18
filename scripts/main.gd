
extends Node2D

const WIDTH := 1280.0
const COL_W := 320.0

var effector_list: Array = []

var spring_anchor: StaticBody2D
var spring_ball: RigidBody2D
var spring_line: Line2D


func _ready() -> void:
	_make_background()
	_make_title()
	_make_joint_demos()
	_make_effector_demos()


func _physics_process(_delta: float) -> void:
	for item in effector_list:
		var area: Area2D = item["area"]
		var kind: String = item["kind"]

		for body in area.get_overlapping_bodies():
			if body is RigidBody2D:
				if kind == "push":
					body.apply_central_force(Vector2(900.0, 0.0))

				elif kind == "attract":
					var direction: Vector2 = area.global_position - body.global_position

					if direction.length() > 5.0:
						body.apply_central_force(
							direction.normalized() * 1000.0
						)

				elif kind == "conveyor":
					body.apply_central_force(Vector2(1200.0, 0.0))

	# Atualiza o desenho da mola a cada quadro de física.
	if is_instance_valid(spring_line):
		_update_spring_visual()


# ==========================================
# FUNDO E TÍTULOS
# ==========================================

func _make_background() -> void:
	queue_redraw()


func _draw() -> void:
	for column in range(4):
		draw_rect(
			Rect2(Vector2(column * COL_W, 55), Vector2(COL_W, 830)),
			Color(0.10 + column * 0.006, 0.12, 0.16, 1),
			true
		)

		if column > 0:
			draw_line(
				Vector2(column * COL_W, 55),
				Vector2(column * COL_W, 885),
				Color(0.35, 0.39, 0.48),
				2.0
			)

	draw_line(
		Vector2(0, 465),
		Vector2(WIDTH, 465),
		Color(0.35, 0.39, 0.48),
		2.0
	)


func _make_title() -> void:
	_label("DEMONSTRAÇÕES 2D — JOINTS E EFFECTORS",
		Vector2(20, 12), 25, Color.WHITE)

	_label("JOINTS (JUNTAS)",
		Vector2(20, 70), 19, Color(0.65, 0.82, 1.0))

	_label("EFFECTORS (EFEITOS)",
		Vector2(20, 480), 19, Color(1.0, 0.78, 0.52))


func _label(
	txt: String,
	pos: Vector2,
	size: int = 16,
	color: Color = Color.WHITE
) -> void:
	var label := Label.new()
	label.text = txt
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	add_child(label)


# ==========================================
# 4 TIPOS DE JOINTS
# ==========================================

func _make_joint_demos() -> void:

	var x := 0.0
	var y := 115.0

	# 1 - FIXED

	_label("1. FIXED (RÍGIDO)",
		Vector2(x + 18, y), 16)

	_label("Duas peças no mesmo corpo físico",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 420.0)

	var compound := RigidBody2D.new()
	compound.position = Vector2(x + 150, y + 170)
	compound.mass = 2.0
	add_child(compound)

	_add_box_part(
		compound,
		Vector2(-34, 0),
		Vector2(62, 24),
		Color(0.25, 0.75, 1.0)
	)

	_add_box_part(
		compound,
		Vector2(34, 0),
		Vector2(62, 24),
		Color(0.25, 0.95, 0.65)
	)

	_circle_body(
		Vector2(x + 90, y + 95),
		12,
		Color(1.0, 0.75, 0.25)
	)

	# 2 - PIN JOINT

	x = 320.0

	_label("2. PIN JOINT",
		Vector2(x + 18, y), 16)

	_label("Gira em torno de um pino",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 420.0)

	var pin_anchor := _static_anchor(
		Vector2(x + 150, y + 180)
	)

	var pin_body := _circle_body(
		Vector2(x + 220, y + 180),
		18,
		Color(1.0, 0.55, 0.3)
	)

	var pin := PinJoint2D.new()
	pin.position = Vector2(x + 150, y + 180)

	add_child(pin)

	pin.node_a = pin.get_path_to(pin_anchor)
	pin.node_b = pin.get_path_to(pin_body)

	_circle_visual(
		Vector2(x + 150, y + 180),
		7,
		Color.WHITE
	)

	# 3 - GROOVE JOINT

	x = 640.0

	_label("3. GROOVE JOINT",
		Vector2(x + 18, y), 16)

	_label("Desliza por um canal",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 420.0)

	var groove_anchor := _static_anchor(
		Vector2(x + 85, y + 180)
	)

	var slider := _circle_body(
		Vector2(x + 175, y + 180),
		17,
		Color(0.9, 0.55, 1.0)
	)

	var groove := GrooveJoint2D.new()
	groove.position = Vector2(x + 85, y + 180)
	groove.length = 150.0
	groove.rotation_degrees = -90.0
	groove.initial_offset = 90.0

	add_child(groove)

	groove.node_a = groove.get_path_to(groove_anchor)
	groove.node_b = groove.get_path_to(slider)

	slider.apply_central_impulse(
		Vector2(180.0, 0.0)
	)

	_add_line(
		Vector2(x + 85, y + 180),
		Vector2(x + 235, y + 180),
		Color(0.8, 0.8, 1.0),
		5.0
	)

	# 4 - SPRING JOINT

	x = 960.0

	_label("4. SPRING JOINT",
		Vector2(x + 18, y), 16)

	_label("Mola com uma extremidade presa",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 420.0)

	# Âncora fixa da mola.
	spring_anchor = _static_anchor(
		Vector2(x + 85, y + 175)
	)

	_circle_visual(
		Vector2.ZERO,
		17,
		Color(1.0, 0.65, 0.25),
		spring_anchor
	)

	# Bola que será movimentada pela mola.
	spring_ball = _circle_body(
		Vector2(x + 225, y + 175),
		17,
		Color(0.35, 0.85, 1.0)
	)

	spring_ball.gravity_scale = 0.0

	# Junta física real.
	var spring := DampedSpringJoint2D.new()
	spring.position = Vector2(x + 155, y + 175)

	spring.length = 140.0
	spring.rest_length = 100.0
	spring.stiffness = 18.0
	spring.damping = 0.5

	add_child(spring)

	spring.node_a = spring.get_path_to(spring_anchor)
	spring.node_b = spring.get_path_to(spring_ball)

	spring_ball.apply_central_impulse(
		Vector2(250.0, 0.0)
	)
	_draw_spring()


# ==========================================
# 4 TIPOS DE EFFECTORS
# ==========================================

func _make_effector_demos() -> void:

	var y := 535.0
	var x := 0.0

	# 1 - AREA / PUSH EFFECTOR

	_label("1. AREA / PUSH",
		Vector2(x + 18, y), 16)

	_label("Área aplica força para a direita",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 850.0)

	# Região que aplica a força.
	var push_area := _area_rect(
		Vector2(x + 155, y + 190),
		Vector2(190, 105),
		Color(0.2, 0.65, 1.0, 0.25)
	)

	effector_list.append({
		"area": push_area,
		"kind": "push"
	})
	_label("FORÇA  →",
		Vector2(x + 105, y + 145),
		14,
		Color(0.5, 0.85, 1.0))

	_circle_body(
		Vector2(x + 95, y + 180),
		14,
		Color(1.0, 0.75, 0.3)
	)

	_circle_body(
		Vector2(x + 135, y + 210),
		14,
		Color(1.0, 0.45, 0.35)
	)

	# 2 - POINT EFFECTOR

	x = 320.0

	_label("2. POINT EFFECTOR",
		Vector2(x + 18, y), 16)

	_label("Ponto atrai os objetos",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 850.0)

	var point_area := _area_circle(
		Vector2(x + 155, y + 190),
		120.0,
		Color(0.7, 0.35, 1.0, 0.14)
	)

	effector_list.append({
		"area": point_area,
		"kind": "attract"
	})

	_circle_body(
		Vector2(x + 65, y + 130),
		13,
		Color(0.4, 0.9, 1.0)
	)

	_circle_body(
		Vector2(x + 245, y + 135),
		13,
		Color(1.0, 0.6, 0.3)
	)

	_circle_visual(
		Vector2(x + 155, y + 190),
		9,
		Color(0.9, 0.7, 1.0)
	)

	# 3 - PLATFORM EFFECTOR

	x = 640.0

	_label("3. PLATFORM EFFECTOR",
		Vector2(x + 18, y), 16)

	_label("Atravessa por baixo; pousa por cima",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 850.0)

	var platform := StaticBody2D.new()
	platform.position = Vector2(x + 155, y + 220)
	add_child(platform)

	var platform_shape := CollisionShape2D.new()
	var platform_rect := RectangleShape2D.new()

	platform_rect.size = Vector2(190, 12)
	platform_shape.shape = platform_rect
	platform_shape.one_way_collision = true

	platform.add_child(platform_shape)

	_rect_visual(
		platform,
		Vector2.ZERO,
		Vector2(190, 12),
		Color(0.3, 0.9, 0.55)
	)

	_circle_body(
		Vector2(x + 155, y + 120),
		17,
		Color(1.0, 0.7, 0.25)
	)

	var upward_ball := _circle_body(
		Vector2(x + 220, y + 270),
		14,
		Color(0.35, 0.8, 1.0)
	)

	upward_ball.apply_central_impulse(
		Vector2(0.0, -520.0)
	)

	# 4 - SURFACE / CONVEYOR EFFECTOR

	x = 960.0

	_label("4. SURFACE / CONVEYOR",
		Vector2(x + 18, y), 16)

	_label("Esteira movimenta os objetos",
		Vector2(x + 18, y + 25), 11, Color.LIGHT_GRAY)

	_floor(x, 850.0)

	var belt_area := _area_rect(
		Vector2(x + 155, y + 210),
		Vector2(220, 90),
		Color(1.0, 0.65, 0.2, 0.12)
	)

	effector_list.append({
		"area": belt_area,
		"kind": "conveyor"
	})

	var belt := StaticBody2D.new()
	belt.position = Vector2(x + 155, y + 265)
	add_child(belt)

	var belt_shape := CollisionShape2D.new()
	var belt_rect := RectangleShape2D.new()

	belt_rect.size = Vector2(220, 12)
	belt_shape.shape = belt_rect
	belt.add_child(belt_shape)

	_rect_visual(
		belt,
		Vector2.ZERO,
		Vector2(220, 12),
		Color(0.95, 0.55, 0.2)
	)

	var belt_wall := StaticBody2D.new()
	belt_wall.position = Vector2(x + 265, y + 215)
	add_child(belt_wall)

	var wall_shape := CollisionShape2D.new()
	var wall_rect := RectangleShape2D.new()

	wall_rect.size = Vector2(12, 100)
	wall_shape.shape = wall_rect
	belt_wall.add_child(wall_shape)

	_rect_visual(
		belt_wall,
		Vector2.ZERO,
		Vector2(12, 100),
		Color(0.95, 0.55, 0.2)
	)

	_circle_body(
		Vector2(x + 75, y + 220),
		16,
		Color(0.35, 0.85, 1.0)
	)


# ==========================================
# OBJETOS E FÍSICA
# ==========================================

func _floor(x: float, y: float) -> void:

	var body := StaticBody2D.new()
	body.position = Vector2(x + 160, y)
	add_child(body)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()

	rect.size = Vector2(280, 14)
	shape.shape = rect

	body.add_child(shape)

	_rect_visual(
		body,
		Vector2.ZERO,
		Vector2(280, 14),
		Color(0.35, 0.42, 0.55)
	)


func _static_anchor(pos: Vector2) -> StaticBody2D:

	var body := StaticBody2D.new()
	body.position = pos
	add_child(body)

	return body


func _circle_body(
	pos: Vector2,
	radius: float,
	color: Color
) -> RigidBody2D:

	var body := RigidBody2D.new()
	body.position = pos
	body.mass = 1.0
	body.gravity_scale = 1.0
	body.linear_damp = 0.15

	add_child(body)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()

	circle.radius = radius
	shape.shape = circle

	body.add_child(shape)

	_circle_visual(
		Vector2.ZERO,
		radius,
		color,
		body
	)

	return body


func _circle_visual(
	pos: Vector2,
	radius: float,
	color: Color,
	parent: Node = self
) -> void:

	var polygon := Polygon2D.new()
	polygon.position = pos
	polygon.color = color

	var points := PackedVector2Array()

	for i in range(24):
		var angle := TAU * float(i) / 24.0

		points.append(
			Vector2(cos(angle), sin(angle)) * radius
		)

	polygon.polygon = points
	parent.add_child(polygon)


func _add_box_part(
	parent: Node,
	offset: Vector2,
	size: Vector2,
	color: Color
) -> void:

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()

	rect.size = size
	shape.shape = rect
	shape.position = offset

	parent.add_child(shape)

	_rect_visual(
		parent,
		offset,
		size,
		color
	)


func _rect_visual(
	parent: Node,
	pos: Vector2,
	size: Vector2,
	color: Color
) -> void:

	var polygon := Polygon2D.new()
	polygon.position = pos
	polygon.color = color

	polygon.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2),
		Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2),
		Vector2(-size.x / 2, size.y / 2)
	])

	parent.add_child(polygon)


# ==========================================
# ÁREAS DOS EFFECTORS
# ==========================================

func _area_rect(
	pos: Vector2,
	size: Vector2,
	color: Color
) -> Area2D:

	var area := Area2D.new()
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitoring = true

	add_child(area)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()

	rect.size = size
	shape.shape = rect

	area.add_child(shape)

	_rect_visual(
		area,
		Vector2.ZERO,
		size,
		color
	)

	return area


func _area_circle(
	pos: Vector2,
	radius: float,
	color: Color
) -> Area2D:

	var area := Area2D.new()
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitoring = true

	add_child(area)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()

	circle.radius = radius
	shape.shape = circle

	area.add_child(shape)

	_circle_visual(
		Vector2.ZERO,
		radius,
		color,
		area
	)

	return area


# ==========================================
# LINHAS E MOLA VISUAL DINÂMICA
# ==========================================

func _add_line(
	a: Vector2,
	b: Vector2,
	color: Color,
	line_width: float
) -> void:

	var line := Line2D.new()
	line.width = line_width
	line.default_color = color

	line.points = PackedVector2Array([
		a,
		b
	])

	add_child(line)


func _draw_spring() -> void:

	spring_line = Line2D.new()
	spring_line.width = 4.0
	spring_line.default_color = Color(1.0, 0.85, 0.35)
	spring_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	spring_line.end_cap_mode = Line2D.LINE_CAP_ROUND

	add_child(spring_line)

	_update_spring_visual()


func _update_spring_visual() -> void:

	if not is_instance_valid(spring_anchor):
		return

	if not is_instance_valid(spring_ball):
		return

	var start: Vector2 = spring_anchor.global_position
	var finish: Vector2 = spring_ball.global_position

	var direction := finish - start
	var distance := direction.length()

	if distance < 1.0:
		return

	var normal := Vector2(-direction.y, direction.x).normalized()

	start += direction.normalized() * 17.0
	finish -= direction.normalized() * 17.0

	var points := PackedVector2Array()
	var segments := 20
	var amplitude := 9.0

	for i in range(segments + 1):

		var t := float(i) / segments
		var point := start.lerp(finish, t)

		if i > 0 and i < segments:
			var offset := amplitude if i % 2 == 0 else -amplitude
			point += normal * offset

		points.append(point)

	spring_line.points = points
