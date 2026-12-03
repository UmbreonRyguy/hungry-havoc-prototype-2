extends Control

@onready var highscore_text: Label = $HighScoreText

func _ready() -> void:
		
	print(Global.score)
	highscore_text.text = "Highscore: " + str(Global.score)

func _on_restart_pressed() -> void:
	# Intialize Score
	Global.reset_score()
	
	# Load Level Scene
	get_tree().change_scene_to_file("res://Scenes/title_screen.tscn")
	
