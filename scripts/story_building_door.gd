extends Area2D
var in_area := 0
var good_to_go := 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.visible = false
	if name.contains("exit"):
		good_to_go = 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.name == "wizard_guy":
		$Label.visible = true
		in_area = 1
		if good_to_go == 1:
			$AnimatedSprite2D.play_backwards("default")
			await wait_time(.3)
			$AnimatedSprite2D.play_backwards("single")
func _on_body_exited(body: Node2D) -> void:
	if body.name == "wizard_guy":
		$Label.visible = false
		in_area = 0
		if good_to_go == 1:
			$AnimatedSprite2D.play("default")
			await wait_time(.3)
			$AnimatedSprite2D.play_backwards("single")



func wait_time(seconds: float) -> void:
	var timer := Timer.new()
	timer.wait_time = seconds
	timer.one_shot = true
	add_child(timer)
	timer.start()
	await timer.timeout	
	timer.queue_free()	
