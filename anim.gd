@tool
extends Node2D

#@export var scene: PackedScene
@export var anim: AnimatedSprite2D
@export var attack_anim_fps: float = 8.0
@export var projectile_sprite: Sprite2D
@export var attack_button: Button
@export var hurt_button: Button

var proj_init_x_pos: float
var proj_speed: int = -500
var proj_shot_frame: int = 2 # 0 indexed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim.sprite_frames.set_animation_speed("attack", attack_anim_fps)
	if projectile_sprite != null:
		proj_init_x_pos = projectile_sprite.position.x
		projectile_sprite.hide()
	anim.animation_finished.connect(_on_animation_finished)
	anim.frame_changed.connect(_on_animation_frame_changed)

func _process(delta: float) -> void:
	if projectile_sprite != null and projectile_sprite.visible:
		projectile_sprite.position.x += proj_speed * delta

func _on_attack_pressed() -> void:
	if projectile_sprite != null:
		projectile_sprite.hide()
		projectile_sprite.position.x = proj_init_x_pos
	attack_button.disabled = true
	hurt_button.disabled = true
	anim.play("attack")

func _on_hurt_pressed() -> void:
	attack_button.disabled = true
	hurt_button.disabled = true
	anim.play("hurt")

func _on_animation_finished():
	attack_button.disabled = false
	hurt_button.disabled = false
	anim.play("idle")

func _on_animation_frame_changed():
	if anim.animation == "attack" \
		and anim.frame == proj_shot_frame \
		and projectile_sprite != null:
		projectile_sprite.show()
