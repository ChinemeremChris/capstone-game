extends PanelContainer
var time_survived = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/SurvivalTime.text = "You survived " + str(time_survived) + " hours"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_retry_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
