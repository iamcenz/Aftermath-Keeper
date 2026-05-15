extends CharacterBody2D

@export var speed: float = 200.0
@export var idle_delay: float = 0.15 # seconds to wait before switching to idle

@onready var anim_player: AnimationPlayer = $AgentAnimator/AnimationPlayer

var last_facing: String = "down"
var idle_timer: float = 0.0


func _physics_process(delta: float) -> void:
	# 1) Build input vector from your actions
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	# 2) Normalize to prevent faster diagonal movement
	if input_vector != Vector2.ZERO:
		input_vector = input_vector.normalized()

	# 3) Movement
	velocity = input_vector * speed
	move_and_slide()

	# 4) Animations (now uses delta for the idle delay)
	_update_animation(input_vector, delta)


func _update_animation(input_vector: Vector2, delta: float) -> void:
	if input_vector != Vector2.ZERO:
		# We are moving: reset idle timer and play walk anim
		idle_timer = 0.0

		# Choose horizontal vs vertical to avoid diagonal flicker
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
		# We are not moving: count time stopped
		idle_timer += delta

		# Only switch to idle after the delay
		if idle_timer >= idle_delay:
			match last_facing:
				"right":
					_play_if_not_playing("idle_right")
				"left":
					_play_if_not_playing("idle_left")
				"up":
					_play_if_not_playing("idle_up")
				_:
					_play_if_not_playing("idle_down")


func _play_if_not_playing(anim_name: String) -> void:
	# Prevent restarting the same animation every frame
	if anim_player.current_animation != anim_name:
		anim_player.play(anim_name)
		
#interactables
var nearby: Interactable = null

@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and nearby:
		nearby.interact(self)

func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby = area

func _on_area_exited(area: Area2D) -> void:
	if area == nearby:
		nearby = null
