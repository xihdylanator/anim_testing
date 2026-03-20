extends CharacterBody2D

# Reference the component and the hitbox
@onready var focus_hitbox = $AnimatedSprite2D/FocusHitbox
@onready var selection_component: Control = $AnimatedSprite2D/FocusHitbox/SelectionComponent

func _ready():
	# 1. Connect the hitbox signals to local functions
	focus_hitbox.mouse_entered.connect(_on_mouse_entered)
	focus_hitbox.mouse_exited.connect(_on_mouse_exited)
	focus_hitbox.focus_entered.connect(_on_focus_entered)
	focus_hitbox.focus_exited.connect(_on_focus_exited)
	
	# 2. Ensure the hitbox can actually receive focus
	focus_hitbox.focus_mode = Control.FOCUS_ALL

func _on_mouse_entered():
	# Grabbing focus is the "cleanest" way to manage selection 
	# if you plan on having gamepad support later.
	focus_hitbox.grab_focus()

func _on_mouse_exited():
	# Check if the mouse actually left the area to prevent flickering
	var mouse_pos = get_global_mouse_position()
	if not focus_hitbox.get_global_rect().has_point(mouse_pos):
		focus_hitbox.release_focus()

func _on_focus_entered():
	# Simply delegate the work to the component
	selection_component.start_highlight()

func _on_focus_exited():
	selection_component.stop_highlight()
