extends Combatant

@export var speed := 80.0
@export var attack_range := 28.0
@export var attack_cooldown := 0.8

var _can_attack := true
var _target: Node2D
var _dying := false

func _ready() -> void:
	super()
	_target = get_tree().get_first_node_in_group("player")
	died.connect(_on_died)

func _physics_process(_delta: float) -> void:
	if _dying or _dead:
		return
	if not _target:
		return

	# Don't move while playing attack/hurt/death animations
	if anim_player:
		var ca := anim_player.current_animation
		if ca.begins_with("attack_") or ca.begins_with("hurt_") or ca.begins_with("death_") or ca.begins_with("die_"):
			velocity = Vector2.ZERO
			return

	var to_target := _target.global_position - global_position
	var dist := to_target.length()

	if dist > attack_range:
		var dir := to_target.normalized()
		last_facing = _dir_to_facing(dir)

		velocity = dir * speed
		move_and_slide()
		_play_walk()
	else:
		velocity = Vector2.ZERO
		_play_idle()

		if _can_attack:
			_do_attack()

func _do_attack() -> void:
	_can_attack = false
	velocity = Vector2.ZERO
	attack()
	await get_tree().create_timer(attack_cooldown).timeout
	_can_attack = true

func _dir_to_facing(dir: Vector2) -> String:
	if abs(dir.x) > abs(dir.y):
		return "right" if dir.x > 0.0 else "left"
	return "down" if dir.y > 0.0 else "up"

func _play_walk() -> void:
	if anim_player == null:
		return
	var a := "walk_%s" % last_facing
	if anim_player.has_animation(a) and anim_player.current_animation != a:
		anim_player.play(a)

func _play_idle() -> void:
	if anim_player == null:
		return
	var a := "idle_%s" % last_facing
	if anim_player.has_animation(a) and anim_player.current_animation != a:
		anim_player.play(a)

func _on_died() -> void:
	if _dying:
		return
	_dying = true

	velocity = Vector2.ZERO

	# Disable body collision safely (deferred) so corpse doesn't trap player
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)

	# Disable combat areas safely (deferred)
	if hurtbox:
		hurtbox.set_deferred("monitoring", false)
		hurtbox.set_deferred("monitorable", false)
	if hitbox:
		hitbox.set_enabled(false)

	# Wait for death animation to finish (Combatant should have played it already)
	if anim_player:
		await anim_player.animation_finished

	call_deferred("queue_free")
