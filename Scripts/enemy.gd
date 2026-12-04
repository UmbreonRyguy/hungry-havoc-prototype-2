class_name Enemy
extends CharacterBody2D

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var sprite: Sprite2D = $Sprite2D

@export var death_heart: PackedScene = preload("res://Scenes/enemy_death_heart.tscn")

@export var speed: float = 20
@export var knockback_strength: float = 120
@export var knockback_damping: float = 240

@export_group("Score")
# Add Pointe everytime the enemy is hit
@export var score_per_hit: int = 1
# Add 5 extra points when the enemy is killed
@export var score_on_kill: int = 5

@export_group("Damage Effect")
@export var damage_effect_length: float = 0.1
@export var damage_effect_color: Color = Color.FIREBRICK

var knockback_vector: Vector2 = Vector2.ZERO


func _process(_delta: float) -> void:
	sprite.global_rotation = 0


func _physics_process(delta: float) -> void:
	look_at(player.global_position)
	set_movement()
	apply_knockback(delta)
	move_and_slide()


func set_movement() -> void:
	var angle: float = global_position.angle_to_point(player.global_position)
	velocity = Vector2.from_angle(angle) * speed


func apply_knockback(delta: float) -> void:
	# Apply knockback
	if knockback_vector.length() > 0.01:
		# Add knockback velocity
		velocity += knockback_vector
		# Dampen Knockback
		var new_len: float = knockback_vector.length() - knockback_damping * delta
		if new_len <= 0: new_len = 0
		knockback_vector = knockback_vector.limit_length(new_len)


func _on_damage_taken(_damage: int, health: int, area: Area2D) -> void:
	sprite.modulate = damage_effect_color
	var timer: SceneTreeTimer = get_tree().create_timer(damage_effect_length)
	timer.timeout.connect(func(): sprite.modulate = Color.WHITE)
	
	if area is ExplosionAttackbox:
		knockback(area.knockback_center.global_position, area.knockback_modifier)
	else:
		knockback(area.global_position)
	
	Global.add_score(score_per_hit)
	
	if health <= 0:
		Global.add_score(score_on_kill)
		kill()


func knockback(source: Vector2, modifier: float = 1):
	# Trigger knockback using collision angle
	var angle: float = global_position.angle_to_point(source)
	knockback_vector = Vector2.from_angle(angle) * -knockback_strength * modifier


func kill() -> void:
	var heart := death_heart.instantiate()
	get_parent().add_child(heart)
	heart.global_position = global_position
	queue_free()
