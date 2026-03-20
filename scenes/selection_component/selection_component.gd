#extends Control
#
#@export var pulse_distance: float = 3.0
#@export var pulse_speed: float = 0.6
#
#var pulse_tween: Tween
#var corners: Dictionary = {}
#var is_active: bool = false
#
#func _ready():
	## 1. Grab all TextureRects
	#for child in get_children():
		#if child is TextureRect:
			#corners[child] = child.position
	#
	## 2. Match parent size
	## If this is added to a Sprite2D, we need to handle it differently 
	## than if added to a CharacterBody2D.
	#_fit_to_parent()
	#
	#modulate.a = 0
	#hide()
#
#func _fit_to_parent():
	#var parent = get_parent()
	#if parent is Sprite2D:
		#var s = parent.get_rect().size
		#size = s
		#position = -s / 2 # Center it over the sprite
	#elif parent is AnimatedSprite2D:
		## For AnimatedSprites, we get the size of the current frame
		#var frame = parent.sprite_frames.get_frame_texture(parent.animation, parent.frame)
		#var s = frame.get_size()
		#size = s
		#position = -s / 2
	#elif parent is CollisionShape2D:
		## Useful for invisible interactables like Ore Nodes
		#if parent.shape is RectangleShape2D:
			#size = parent.shape.size
			#position = -size / 2
#
#func start_highlight():
	#print("start highlight")
	#if is_active: return
	#is_active = true
	#_fit_to_parent() # Re-sync in case the parent changed (e.g. sprite swap)
	#
	#show()
	#if pulse_tween: pulse_tween.kill()
	#
	#pulse_tween = create_tween().set_loops().set_parallel(true)
	#
	## Move Inward
	#pulse_tween.tween_property(self, "modulate:a", 1.0, pulse_speed)
	#for node in corners.keys():
		#var target = _get_target(node, corners[node], pulse_distance)
		#pulse_tween.tween_property(node, "position", target, pulse_speed).from(corners[node])
	#
	## Move Outward
	#pulse_tween.chain()
	#for node in corners.keys():
		#pulse_tween.tween_property(node, "position", corners[node], pulse_speed)
#
#func stop_highlight():
	#print("stop highlight")
	#is_active = false
	#if pulse_tween: pulse_tween.kill()
	#var fade = create_tween()
	#fade.tween_property(self, "modulate:a", 0.0, 0.2)
	#fade.finished.connect(hide)
#
#func _get_target(node: Control, start: Vector2, dist: float) -> Vector2:
	#var target = start
	#if "left" in node.name.to_lower(): target.x += dist
	#elif "right" in node.name.to_lower(): target.x -= dist
	#if "top" in node.name.to_lower(): target.y += dist
	#elif "bottom" in node.name.to_lower(): target.y -= dist
	#return target

extends Control

@onready var top_left: TextureRect = $TopLeft
@onready var top_right: TextureRect = $TopRight
@onready var bottom_left: TextureRect = $BottomLeft
@onready var bottom_right: TextureRect = $BottomRight
@export var shift_corners_down: float = 5.0
@export var collapse_corner_in: float = 10.0

## --- Configuration ---
@export_group("Animation")
@export var pulse_distance: float = 3.0
@export var pulse_speed: float = 0.6
@export var trans_type: Tween.TransitionType = Tween.TRANS_SINE

@export_group("Sizing")
## Optional: Use a specific node (like a ReferenceRect) to define the highlight area.
@export var size_reference_node: Control 
## Manual adjustment to 'shrink' or 'expand' the box from the sprite's edge.
@export var box_margin: Vector2 = Vector2.ZERO
## Manual adjustment to shift the entire box (e.g., move it down to the feet).
@export var box_offset: Vector2 = Vector2.ZERO

var pulse_tween: Tween
var corners: Dictionary = {}
var is_active: bool = false

func _ready():
	# Collapse corners in to account for sprite blank space
	resize_corners()
	
	# 1. Setup Hitbox Behavior
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	
	# 2. Connect signals to itself
	mouse_entered.connect(grab_focus)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(start_highlight)
	focus_exited.connect(stop_highlight)
	
	# 3. Store corners
	for child in get_children():
		if child is TextureRect:
			corners[child] = child.position
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	modulate.a = 0
	hide()

func _on_mouse_exited():
	if not get_global_rect().has_point(get_global_mouse_position()):
		release_focus()

func resize_corners():
	#var new_x_y = reference_rect.get_global_position()
	top_left.position.x += collapse_corner_in
	#top_left.position.x -= new_x_y.x
	top_left.position.y += shift_corners_down
	#top_left.position.y += new_x_y.y
	top_right.position.x -= collapse_corner_in
	top_right.position.y += shift_corners_down
	bottom_left.position.x += collapse_corner_in
	bottom_left.position.y += shift_corners_down
	bottom_right.position.x -= collapse_corner_in
	bottom_right.position.y += shift_corners_down

func _fit_to_target():
	var target_size: Vector2
	var target_pos: Vector2 = Vector2.ZERO
	
	if size_reference_node:
		# Use the manually placed ReferenceRect
		target_size = size_reference_node.size
		target_pos = size_reference_node.position
	else:
		# Fallback: Guess based on parent sprite
		var parent = get_parent()
		if parent is Sprite2D or parent is AnimatedSprite2D:
			var rect = parent.get_rect()
			target_size = rect.size
			target_pos = rect.position # Usually handles the centered offset
	
	# Apply manual tweaks
	size = target_size - (box_margin * 2)
	position = target_pos + box_margin + box_offset

func start_highlight():
	if is_active: return
	is_active = true
	_fit_to_target()
	
	show()
	if pulse_tween: pulse_tween.kill()
	
	pulse_tween = create_tween().set_loops()
	pulse_tween.set_parallel(true)
	
	# Inward
	pulse_tween.tween_property(self, "modulate:a", 1.0, pulse_speed)
	for node in corners.keys():
		var target = _get_target(node, corners[node], pulse_distance)
		pulse_tween.tween_property(node, "position", target, pulse_speed).from(corners[node])
	
	# Outward
	pulse_tween.chain()
	for node in corners.keys():
		pulse_tween.tween_property(node, "position", corners[node], pulse_speed)

func stop_highlight():
	is_active = false
	if pulse_tween: pulse_tween.kill()
	var fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.2)
	fade.finished.connect(hide)

func _get_target(node: Control, start: Vector2, dist: float) -> Vector2:
	var target = start
	var n_name = node.name.to_lower()
	if "left" in n_name: target.x += dist
	elif "right" in n_name: target.x -= dist
	if "top" in n_name: target.y += dist
	elif "bottom" in n_name: target.y -= dist
	return target
