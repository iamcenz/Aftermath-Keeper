class_name Hitbox
extends Area2D

@export var owner_combatant: Node
@export var damage: int = 1

func _ready() -> void:
	# Start OFF so touching doesn't cause hits
	monitoring = false
	monitorable = false

func set_enabled(v: bool) -> void:
	# Must be deferred because enabling/disabling can happen during physics query flush
	set_deferred("monitoring", v)
	set_deferred("monitorable", v)
