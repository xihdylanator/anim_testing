#extends Control
#
#var pulse_tween: Tween
#@onready var top_left: TextureRect = $TopLeft
#var top_left_start: Vector2
#var top_left_finish: Vector2
#@onready var top_right: TextureRect = $TopRight
#var top_right_start: Vector2
#var top_right_finish: Vector2
#@onready var bottom_left: TextureRect = $BottomLeft
#var bottom_left_start: Vector2
#var bottom_left_finish: Vector2
#@onready var bottom_right: TextureRect = $BottomRight
#var bottom_right_start: Vector2
#var bottom_right_finish: Vector2
#
### Pixel distance to move in both x and y directions
#@export var pulse_distance: float = 3.0
### Scale added / removed each pulse half-cycle (e.g. 0.08 = ±8%)
#@export var pulse_scale: float = 0.08
### Full pulse cycles per second
#@export var pulse_speed: float = 0.65
### Trans type used for tween
#@export var trans_type: int = Tween.TRANS_BOUNCE
#
#func _ready():	
	#top_left_start = top_left.position
	#top_left_finish.x = top_left_start.x + pulse_distance
	#top_left_finish.y = top_left_start.y + pulse_distance
	#top_right_start	= top_right.position
	#top_right_finish.x = top_right_start.x - pulse_distance
	#top_right_finish.y = top_right_start.y + pulse_distance
	#bottom_left_start = bottom_left.position
	#bottom_left_finish.x = bottom_left_start.x + pulse_distance
	#bottom_left_finish.y = bottom_left_start.y - pulse_distance
	#bottom_right_start = bottom_right.position
	#bottom_right_finish.x = bottom_right_start.x - pulse_distance
	#bottom_right_finish.y = bottom_right_start.y - pulse_distance
	#
	#pulse_tween = create_tween().set_loops()
	### PULSE START
	##pulse_tween.tween_property(top_left, "position", top_left_finish, pulse_speed).from(top_left_start).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.tween_property(top_left, "position", top_left_finish, pulse_speed).from(top_left_start).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(top_right, "position", top_right_finish, pulse_speed).from(top_right_start).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(top_right, "position", top_right_finish, pulse_speed).from(top_right_start).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(bottom_left, "position", bottom_left_finish, pulse_speed).from(bottom_left_start).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(bottom_left, "position", bottom_left_finish, pulse_speed).from(bottom_left_start).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(bottom_right, "position", bottom_right_finish, pulse_speed).from(bottom_right_start).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(bottom_right, "position", bottom_right_finish, pulse_speed).from(bottom_right_start).set_trans(trans_type)
	#
	### PULSE RETURN
	##pulse_tween.tween_property(top_left, "position", top_left_start, pulse_speed).from(top_left_finish).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.tween_property(top_left, "position", top_left_start, pulse_speed).from(top_left_finish).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(top_right, "position", top_right_start, pulse_speed).from(top_right_finish).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(top_right, "position", top_right_start, pulse_speed).from(top_right_finish).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(bottom_left, "position", bottom_left_start, pulse_speed).from(bottom_left_finish).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(bottom_left, "position", bottom_left_start, pulse_speed).from(bottom_left_finish).set_trans(trans_type)
	##pulse_tween.parallel().tween_property(bottom_right, "position", bottom_right_start, pulse_speed).from(bottom_right_finish).set_ease(Tween.EASE_IN_OUT)
	#pulse_tween.parallel().tween_property(bottom_right, "position", bottom_right_start, pulse_speed).from(bottom_right_finish).set_trans(trans_type)

extends Control

## Pixel distance to move in both x and y directions
@export var pulse_distance: float = 2.0
## Full pulse cycles per second
@export var pulse_speed: float = 0.4
## Full pulse cycles per second
@export var fade_speed: float = 0.2
## Trans type used for tween
@export var trans_type: Tween.TransitionType = Tween.TRANS_SINE

var pulse_tween: Tween
var corners: Dictionary = {}
var is_active: bool = false # Guard variable to prevent spam

func _ready():
	# Reset dictionary to ensure it's clean
	corners.clear()
	# Automatically find and store the 4 corners and their starting positions
	# This avoids having 4 @onready variables
	for child in get_children():
		if child is TextureRect:
			corners[child] = child.position
	
	# Start hidden
	modulate.a = 0
	hide()

func start_highlight():
	if is_active: return # Stop the function if already running
	is_active = true

	show()
	if pulse_tween:
		pulse_tween.kill()
	
	pulse_tween = create_tween().set_loops()
	pulse_tween.set_parallel(true) # Run all corner movements at once
	# Fade in the whole panel
	pulse_tween.tween_property(self, "modulate:a", 1.0, fade_speed)
	# Build the "Inward" movement
	for node in corners.keys():
		var start_pos = corners[node]
		var target_pos = calculate_pulse_target(node, start_pos, pulse_distance)
		print("%s is starting at %s with a target of %s." % [node.name, start_pos, target_pos])
		pulse_tween.tween_property(node, "position", target_pos, pulse_speed).from(start_pos).set_trans(trans_type)
	
	# Build the "Return" movement
	# .chain() tells the tween to wait until the inward movement finishes
	pulse_tween.chain() 
	for node in corners.keys():
		var start_pos = corners[node]
		var target_pos = calculate_pulse_target(node, start_pos, pulse_distance)
		print("%s is starting at %s with a target of %s." % [node.name, target_pos, start_pos])
		pulse_tween.tween_property(node, "position", start_pos, pulse_speed).from(target_pos).set_trans(trans_type)
		#pulse_tween.tween_property(node, "position", start_pos, pulse_speed)

func stop_highlight():
	is_active = false
	if pulse_tween:
		pulse_tween.kill()
	
	# Smoothly fade out before hiding
	var fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, fade_speed)
	fade.finished.connect(hide)

## Helper function to decide which way a corner should move
func calculate_pulse_target(node: TextureRect, start: Vector2, dist: float) -> Vector2:
	var target = start
	# Use the node name to determine direction
	var n_name = node.name.to_lower()
	# Move X
	if "left" in n_name: target.x += dist
	elif "right" in n_name: target.x -= dist
	# Move Y
	if "top" in n_name: target.y += dist
	elif "bottom" in n_name: target.y -= dist
	return target
