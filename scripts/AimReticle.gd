class_name AimReticle
extends Control

## Mira desenhada em código (sem textura): cruz fina no centro da tela quando o
## arqueiro está mirando e um anel no inimigo travado. Fica num CanvasLayer
## próprio do ArcheryController, então não depende do HUD principal.

const COLOR_FREE := Color(1.0, 0.96, 0.86, 0.88)
const COLOR_LOCK := Color(1.0, 0.78, 0.28, 0.95)
const COLOR_SHADOW := Color(0.06, 0.03, 0.02, 0.55)

var locked := false
var target_screen := Vector2.ZERO
var show_target := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var center := size * 0.5
	var color := COLOR_LOCK if locked else COLOR_FREE
	var radius := 11.0 if locked else 14.0
	# Sombra por baixo para ler em céu claro e grama.
	_draw_cross(center, color.darkened(0.75) * 0.6, radius + 1.5, 0.0)
	_draw_cross(center, color, radius, 2.0)
	if show_target:
		draw_arc(target_screen, 22.0, 0.0, TAU, 28, COLOR_SHADOW, 4.5, true)
		draw_arc(target_screen, 22.0, 0.0, TAU, 28, color, 2.2, true)
		# Quatro pontas do anel de trava.
		for i in 4:
			var angle := float(i) * PI * 0.5 + PI * 0.25
			var dir := Vector2(cos(angle), sin(angle))
			draw_line(target_screen + dir * 18.0, target_screen + dir * 28.0,
				COLOR_SHADOW, 4.5, true)
			draw_line(target_screen + dir * 18.0, target_screen + dir * 28.0,
				color, 2.2, true)


func _draw_cross(center: Vector2, color: Color, gap: float, width: float) -> void:
	if width <= 0.0:
		# Sombra: cópia deslocada um pixel para baixo.
		center += Vector2(0.0, 1.5)
		width = 2.0
		draw_arc(center, gap + 2.0, 0.0, TAU, 24, color, 3.2, true)
		for i in 4:
			var dir := Vector2.RIGHT.rotated(float(i) * PI * 0.5)
			draw_line(center + dir * (gap + 3.0), center + dir * (gap + 11.0),
				color, 3.2, true)
		return
	draw_arc(center, gap, 0.0, TAU, 24, color, width, true)
	draw_circle(center, 1.6, color)
	for i in 4:
		var dir := Vector2.RIGHT.rotated(float(i) * PI * 0.5)
		draw_line(center + dir * (gap + 3.0), center + dir * (gap + 11.0),
			color, width, true)
