extends Node

# === SETTINGS ===
@export var target_fps := 60
@export var min_scale := 0.6
@export var max_scale := 1.0
@export var scale_step := 0.05

@export var render_distance := 50.0  # JARAK RENDER

var current_scale := 1.0
var frame_times := []
var max_samples := 30

@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	Engine.max_fps = target_fps
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

func _process(delta):
	update_fps(delta)
	adjust_resolution()
	update_render_distance()

func update_fps(delta):
	frame_times.append(delta)
	if frame_times.size() > max_samples:
		frame_times.pop_front()

func get_avg_fps():
	if frame_times.is_empty():
		return target_fps
	
	var avg = 0.0
	for t in frame_times:
		avg += t
	
	avg /= frame_times.size()
	return 1.0 / avg

func adjust_resolution():
	var fps = get_avg_fps()

	if fps < target_fps - 5:
		current_scale = max(min_scale, current_scale - scale_step)
		apply_scale()

	elif fps > target_fps + 5:
		current_scale = min(max_scale, current_scale + scale_step)
		apply_scale()

func apply_scale():
	get_viewport().scaling_3d_scale = current_scale


# =========================
# 🔥 RENDER DISTANCE SYSTEM
# =========================
func update_render_distance():
	if player == null:
		return

	var objects = get_tree().get_nodes_in_group("renderable")

	for obj in objects:
		if not obj is Node3D:
			continue

		var dist = player.global_position.distance_to(obj.global_position)

		if dist > render_distance:
			obj.visible = false
		else:
			obj.visible = true
