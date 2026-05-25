extends Combatant

@export var speed: float = 200.0
@export var idle_delay: float = 0.15

@onready var interaction_area: Area2D = $InteractionArea

var idle_timer: float = 0.0
var nearby: Interactable = null


func _ready() -> void:
	# This sets up HP, hitbox damage, owners, signals, etc.
	super()

	# Set Combatant's anim_player reference (since Combatant exports it, but you can assign here too)
	if anim_player == null:
		anim_player = $AgentAnimator/AnimationPlayer

	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)


func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	if input_vector != Vector2.ZERO:
		input_vector = input_vector.normalized()

	velocity = input_vector * speed
	move_and_slide()

	_update_animation(input_vector, delta)


func _unhandled_input(event: InputEvent) -> void:
	# interact/pickups (your original behavior)
	if event.is_action_pressed("interact") and nearby:
		nearby.interact(self)

	# attack
	if event.is_action_pressed("attack"):
		attack()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby = area


func _on_area_exited(area: Area2D) -> void:
	if area == nearby:
		nearby = null


func _update_animation(input_vector: Vector2, delta: float) -> void:
	# Don't override combat animations
	if anim_player:
		var ca := anim_player.current_animation
		if ca.begins_with("attack_") or ca.begins_with("hurt_") or ca.begins_with("die_"):
			return

	if input_vector != Vector2.ZERO:
		idle_timer = 0.0

		if abs(input_vector.x) > abs(input_vector.y):
			if input_vector.x > 0:
				last_facing = "right"
				_play_if_not_playing("walk_right")
			else:
				last_facing = "left"
				_play_if_not_playing("walk_left")
		else:
			if input_vector.y > 0:
				last_facing = "down"
				_play_if_not_playing("walk_down")
			else:
				last_facing = "up"
				_play_if_not_playing("walk_up")
	else:
		idle_timer += delta
		if idle_timer >= idle_delay:
			_play_if_not_playing("idle_%s" % last_facing)


func _play_if_not_playing(anim_name: String) -> void:
	if anim_player and anim_player.current_animation != anim_name:
		anim_player.play(anim_name)
