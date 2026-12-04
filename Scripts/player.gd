class_name Player
extends CharacterBody2D

enum CharacterClass {
	MELEE,
	RANGED,
	BOMBER
}

signal crate_collected(total: int)


@export var characterClass: CharacterClass = CharacterClass.RANGED
@export var speed: float = 80
@export var damaged_invincibility_duration: float = 1


@export_group("Dash Dodge")
@export var dash_distance = 100.0
@export var invincibility_duration = 0.4 # in seconds

@export_group("Attack Speeds")
## Attacks per second
@export var melee_attack_speed: float = 1.5
## Attacks per second
@export var ranged_attack_speed: float = 2.5
## Attacks per second
@export var bomber_attack_speed: float = 1.5

@export_group("Knockback Effect")
## Controls the knockback when the player is hit
@export var knockback_strength: float = 120
@export var knockback_damping: float = 240

@export_group("Damage Effect")
@export var damage_effect_length: float = 0.1
@export var damage_effect_color: Color = Color.FIREBRICK

@onready var health_component: HealthComponent = $HealthComponent
@onready var bullet_spawn_point: Node2D = $BulletSpawnPoint
@onready var sprite: Sprite2D = $Sprite2D
@onready var melee_attackbox: ExplosionAttackbox = $MeleeAttackbox
@onready var melee_sprite: Sprite2D = $MeleeAttackbox/Sprite2D


const BAGUETTE_BOMB = preload("uid://djhou7dt63nte")
const PIZZA_PROJECTILE = preload("uid://fjvaj5uw6ird")

var input_vector: Vector2 = Vector2.ZERO
var knockback_vector: Vector2 = Vector2.ZERO
var attack_cooldown: float = 0
var invincibility_cooldown: float = 0
var cratesCollected = 0
#var score = 0

var hearts_list : Array[TextureRect]


func _ready() -> void:
	characterClass = Global.characterClass
	
	var hearts_parent = $"../HealthUI/HBoxContainer"
	for child in hearts_parent.get_children():
		hearts_list.append(child)
	print(hearts_list)


func _process(delta: float) -> void:
	_process_attack(delta)


func _process_attack(delta: float) -> void:
	attack_cooldown -= delta
	if attack_cooldown <= 0 && Input.is_action_pressed("Attack"):
		# Attack and Reset cooldown
		match characterClass:
			CharacterClass.MELEE:
				melee_attack()
				attack_cooldown = 1 / melee_attack_speed
			CharacterClass.RANGED:
				ranged_attack()
				attack_cooldown = 1 / ranged_attack_speed
			CharacterClass.BOMBER:
				bomber_attack()
				attack_cooldown = 1 / bomber_attack_speed


func melee_attack() -> void:
	melee_attackbox.explode()
	melee_sprite.visible = true
	get_tree().create_timer(0.1).timeout.connect(func(): melee_sprite.visible = false)

	
func ranged_attack() -> void:
	var pizza: Area2D = PIZZA_PROJECTILE.instantiate()
	pizza.global_transform = bullet_spawn_point.global_transform
	add_sibling(pizza)


func bomber_attack() -> void:
	var baguette: RigidBody2D = BAGUETTE_BOMB.instantiate()
	baguette.global_transform = bullet_spawn_point.global_transform
	add_sibling(baguette)


func _physics_process(delta: float) -> void:
	movement_input()
	rotate_with_movement()
	apply_knockback(delta)
	move_and_slide()


func movement_input() -> void:
	# Get movement input
	input_vector.x = Input.get_axis("Move Left", "Move Right")
	input_vector.y = Input.get_axis("Move Up", "Move Down")
	input_vector = input_vector.normalized()
	
	# Set velocity
	velocity = input_vector * speed

# Can double down as a dash or dodge mechanic
func dash() -> void:
	var facing: Vector2 = Vector2.RIGHT.rotated(global_rotation)
	move_and_collide(facing * dash_distance)
	#dash_sound.play()

func invincibility(duration: float = invincibility_duration) -> void:
	#set_collision_mask_value(3, false)
	#await get_tree().create_timer(duration).timeout
	#set_collision_mask_value(3, true)
	health_component.invincible = true
	await get_tree().create_timer(duration).timeout
	health_component.invincible = false


func rotate_with_movement() -> void:
	look_at(position + input_vector* 100)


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
	print("PLAYER: ", health)
	
	invincibility(damaged_invincibility_duration)
	
	# Update Heart Display
	for i in range(hearts_list.size()):
		hearts_list[i].visible = i < health
	
	sprite.modulate = damage_effect_color
	var timer: SceneTreeTimer = get_tree().create_timer(damage_effect_length)
	timer.timeout.connect(func(): sprite.modulate = Color.WHITE)
	
	# Trigger knockback using collision angle
	var angle: float = global_position.angle_to_point(area.global_position)
	knockback_vector = Vector2.from_angle(angle) * -knockback_strength
	
	if health <= 0:
		kill()

func kill() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/highscore.tscn")

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("crate"):
		area.queue_free()
		cratesCollected += 1
		print(cratesCollected)
		crate_collected.emit(cratesCollected)
			
			
