extends Camera2D
@export var start_path: NodePath
#@export var dialog_node: Node
@export var speed: float = 5.0
#@export var slime_path: NodePath
@onready var start_script = get_node(start_path)
#@onready var slime_script = get_node(slime_path)

var target: Node2D
var main_area := 0
var start := 1
var first_start := 1
var rand_selected := 1
var selected := 3
var prev_selected := -1
var default_zoom := Vector2(0.5, 0.5)
var zoomed_in := Vector2(0.8, 0.8)
var dialog_zoom := false
var prev_dialog_zoom := 0
var intro_running := false
var sharp_camera := false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if main_area == 1:
		_main_area()
	else:
		limit_enabled = false
	start = start_script.start
	if start == 1 and first_start == 1 and not intro_running:
		selected = 3 #menu is 3
		intro_running = true
		run_intro()
		await wait_time(8)
		return
	rand_selected = selected
	#add dialog camera angles if need be
	if selected != prev_selected:
		_update_target()
	if target:
		if sharp_camera:
			global_position = target.global_position
		else:
			if selected == 3:
				global_position = target.global_position
			else:
				global_position = global_position.lerp(target.global_position, 1.0 - exp(-speed * delta))

	
func run_intro() -> void:
	await wait_time(1) #emulate start
	intro_running = false
	first_start = 0
	selected = 0
func _update_target():
	prev_selected = selected
	target = null
	match selected:
		0:
			target = get_node_or_null("../wizard_guy")
		3:
			target = get_node_or_null("../start_tracker")
	if target == null:
		print("Camera target is null. selected =", selected)

func _main_area():
	limit_enabled = true
	limit_left = 11
	limit_right = 25001
	limit_top = -407
	limit_bottom = 2637

func wait_time(seconds: float) -> void:
	var timer := Timer.new()
	timer.wait_time = seconds
	timer.one_shot = true
	add_child(timer)
	timer.start()
	await timer.timeout	
	timer.queue_free()	
