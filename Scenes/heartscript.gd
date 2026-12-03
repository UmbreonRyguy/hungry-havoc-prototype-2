extends Sprite2D

@export var textures: Array[Texture2D] = []
#Tween to play when heart spawns in
func _ready() -> void:
	#Pick Random Line
	texture = textures.pick_random()
	#Set Scale Small
	scale = Vector2(0.5, 0.55)
	#Tweens Play in Unison
	var tween := create_tween().set_parallel(true)
	#Scale Up
	tween.tween_property(self, "scale", Vector2.ONE, 1.0)
	#Move Up
	tween.tween_property(self, "position:y", position.y-30, 1.0)
	#Fade Out
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.5)
	#Delete Sprite
	tween.chain().tween_callback(queue_free)
	
