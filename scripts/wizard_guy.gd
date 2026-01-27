extends CharacterBody2D

@onready var CoyoteTimer: Timer = $CoyoteTimer
@onready var JumpBufferTimer: Timer = $JumpBufferTimer

var coyote_time_activated: bool = false

const jump_height: float = -1300.0
var gravity: float = 12.0
const max_gravity: float = 40
const max_speed: float = 990
const acceleration: float = 13 #originally 8
const friction: float = 10
func _ready() -> void:
	pass
func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var velocity_weight: float = delta * (acceleration if x_input else friction)
	velocity.x = lerp(velocity.x, x_input * max_speed, velocity_weight)
	if is_on_floor():
		coyote_time_activated = false
		gravity = lerp(gravity, 12.0, delta)
	else:
		if CoyoteTimer.is_stopped() and !coyote_time_activated:
			CoyoteTimer.start()
			coyote_time_activated = true
		gravity = lerp(gravity, max_gravity, 12.0 * delta)
	if Input.is_action_just_pressed("jump") or is_on_ceiling(): #ceiling not needed
		if JumpBufferTimer.is_stopped():
			JumpBufferTimer.start()
	if !JumpBufferTimer.is_stopped() and (!CoyoteTimer.is_stopped() or is_on_floor()):
		velocity.y = jump_height
		JumpBufferTimer.stop()
		CoyoteTimer.stop()
		coyote_time_activated = true
	if velocity.y < jump_height/2.0:
		var head_collision: Array = [$Left_HeadNudge.is_colliding(), $Left_HeadNudge2.is_colliding(), $Right_HeadNudge.is_colliding(), $Right_HeadNudge2.is_colliding()]
		if head_collision.count(true) == 1:
			if head_collision[0]:
				global_position.x += 1.75
			if head_collision[2]:
				global_position.x -= 1.75
	if velocity.y > -30 and velocity.y < -5 and abs(velocity.x) > 3:
		if $Left_LedgeHop.is_colliding() and !$Left_LedgeHop2 and velocity.x < 0:
			velocity.y += jump_height/3.25
		if $Right_LedgeHop.is_colliding() and !$Right_LedgeHop2.is_colliding() and velocity.x > 0:
			velocity.y += jump_height/3.25
	velocity.y += gravity
	move_and_slide()
