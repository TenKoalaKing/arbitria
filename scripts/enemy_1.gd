extends CharacterBody2D

@export var target_player_path: NodePath
@onready var target_player = get_node(target_player_path)
@onready var anim_sprite = $AnimatedSprite2D
@onready var particles = $AttackParticles
@onready var health_bar = $HealthBar




var health: int = 30
var current_attack_damage: int = 0
var is_active_hitbox: bool = false
var damage_cooldown: float = 0.0
var is_dying: bool = false
var is_hurt: bool = false
var is_attacking: bool = false
var rand_attack := 0
func _ready():
	anim_sprite.animation_finished.connect(_on_animation_finished)
	anim_sprite.frame_changed.connect(_on_frame_changed)
	health_bar.max_value = health
	health_bar.value = health
	health_bar.show_percentage = false
	health_bar.scale = Vector2(0.5, 0.5)
func _physics_process(_delta):
	if is_dying or is_hurt:
		return
		
	if target_player:
		if target_player.global_position.x < global_position.x:
			anim_sprite.flip_h = true
			particles.position.x = -abs(particles.position.x)
		else:
			anim_sprite.flip_h = false
			particles.position.x = abs(particles.position.x)
			
		var distance = global_position.distance_to(target_player.global_position)
		rand_attack = randi_range(1,3)
		if distance < 50 and not is_attacking and rand_attack == 1:
			start_attack()
		elif not is_attacking:
			anim_sprite.play("idle")

func start_attack():
	is_attacking = true
	current_attack_damage = randi_range(5, 10)
	anim_sprite.play("attack")
	particles.restart()
	particles.emitting = true

func take_damage(amount: int):
	health -= amount
	health_bar.value = health
	damage_cooldown = 1.0
	
	if health <= 0:
		get_tree().reload_current_scene()
	else:
		is_hurt = true
		is_attacking = false
		anim_sprite.play("hit")

func die():
	is_dying = true
	set_physics_process(false)
	anim_sprite.stop()
	modulate.a = 0.5
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _on_animation_finished(): #set a fixed amount of time for 0this function which affects rest of program
	if anim_sprite.animation == "attack":
		is_attacking = false
		is_active_hitbox = false
	elif anim_sprite.animation == "hit":
		is_hurt = false
		is_attacking = false



func _on_frame_changed():
	if anim_sprite.animation == "attack":
		if anim_sprite.frame == 2: 
			is_active_hitbox = true
		elif anim_sprite.frame == 4:
			is_active_hitbox = false
