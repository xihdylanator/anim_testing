extends CharacterBody2D

@onready var panel: Panel = $AnimatedSprite2D/FocusHitbox/Panel
@onready var focus_hitbox: Control = $AnimatedSprite2D/FocusHitbox

func _ready():
	# Use the hitbox signals only
	focus_hitbox.focus_entered.connect(_on_focus_entered)
	focus_hitbox.focus_exited.connect(_on_focus_exited)
	focus_hitbox.mouse_entered.connect(_on_mouse_entered)
	focus_hitbox.mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered():
	if not focus_hitbox.has_focus():
		focus_hitbox.grab_focus()

func _on_mouse_exited():
	# Only release if the mouse is ACTUALLY outside the hitbox area
	# This prevents the "vibrating" flicker if the mouse is right on the edge
	if not focus_hitbox.get_global_rect().has_point(get_global_mouse_position()):
		focus_hitbox.release_focus()

func _on_focus_entered():
	panel.start_highlight()

func _on_focus_exited():
	panel.stop_highlight()
