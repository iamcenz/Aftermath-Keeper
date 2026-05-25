class_name Hurtbox
extends Area2D

@export var owner_combatant: Node
signal got_hit(incoming: Hitbox)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is Hitbox:
		# Ignore our own hitbox
		if area.owner_combatant == owner_combatant:
			return

		got_hit.emit(area)
