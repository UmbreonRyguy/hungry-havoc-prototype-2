class_name ExplosionAttackbox
extends Attackbox

@export var knockback_center: Node2D = self
@export var knockback_modifier: float = 1

func explode() -> void:
	var areas: Array[Area2D] = get_overlapping_areas()
	for a in areas:
		a.area_entered.emit(self)
			
