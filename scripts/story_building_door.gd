extends Area2D
var in_area := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.name == "wizard_guy":
		$Label.visible = true
		in_area = 1


func _on_body_exited(body: Node2D) -> void:
	if body.name == "wizard_guy":
		$Label.visible = false
		in_area = 0
