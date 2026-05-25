class_name Combatant
extends CharacterBody2D

signal hp_changed(current: int, max_hp: int)
signal died

@export var stats: CombatStats
@export var anim_player: AnimationPlayer
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox

@export var last_facing: String = "down"

var hp: int = 0
var _invulnerable := false
var _dead := false


func _ready() -> void:
	# ---- Hard checks so missing Inspector wiring is obvious ----
	if stats == null:
		push_error("%s: stats is NULL. Assign a CombatStats .tres to 'stats' in the Inspector." % name)
		return

	if anim_player == null:
		# Optional auto-find: if your scene uses this exact path, it will fill automatically
		if has_node("AgentAnimator/AnimationPlayer"):
			anim_player = get_node("AgentAnimator/AnimationPlayer") as AnimationPlayer
		else:
			push_error("%s: anim_player is NULL. Assign AgentAnimator/AnimationPlayer to 'anim_player' in Inspector." % name)
			# not returning because combat can still work without animation

	if hurtbox == null:
		# Optional auto-find by child name
		if has_node("Hurtbox"):
			hurtbox = get_node("Hurtbox") as Hurtbox
		else:
			push_error("%s: hurtbox is NULL. Add/assign a Hurtbox node to 'hurtbox' in Inspector." % name)
			return

	if hitbox == null:
		if has_node("Hitbox"):
			hitbox = get_node("Hitbox") as Hitbox
		else:
			push_error("%s: hitbox is NULL. Add/assign a Hitbox node to 'hitbox' in Inspector." % name)
			return

	# ---- Initialize HP + wiring ----
	hp = stats.max_hp
	hp_changed.emit(hp, stats.max_hp)

	# Owners + damage wiring
	hitbox.damage = stats.damage
	hitbox.owner_combatant = self
	hurtbox.owner_combatant = self

	# Make sure hitbox starts OFF (prevents "touch kills")
	hitbox.set_enabled(false)

	# Connect hurtbox signal
	if not hurtbox.got_hit.is_connected(_on_got_hit):
		hurtbox.got_hit.connect(_on_got_hit)

	#print("%s ready. HP=%d DMG=%d" % [name, stats.max_hp, stats.damage])


var _attacking := false

func is_attacking() -> bool:
	return _attacking

func attack() -> void:
	if _dead or _attacking:
		return

	_attacking = true
	velocity = Vector2.ZERO  # stop moving immediately
	_play_dir("attack")

	hitbox.set_enabled(true)
	await get_tree().create_timer(0.12).timeout
	hitbox.set_enabled(false)

	# let the attack animation finish (or use a small lock)
	await get_tree().create_timer(0.25).timeout
	_attacking = false


func _on_got_hit(incoming: Hitbox) -> void:
	# Called when our Hurtbox overlaps a Hitbox.
	if _dead or _invulnerable:
		return

	if incoming.owner_combatant == self:
		return

	print("%s GOT HIT for %d by %s" % [name, incoming.damage, str(incoming.owner_combatant)])
	take_damage(incoming.damage)


func take_damage(amount: int) -> void:
	hp = max(0, hp - amount)
	hp_changed.emit(hp, stats.max_hp)

	if hp <= 0:
		die()
		return

	_invulnerable = true
	_play_dir("hurt")
	await get_tree().create_timer(0.25).timeout
	_invulnerable = false


func die() -> void:
	if _dead:
		return

	_dead = true
	_play_dir("death")
	died.emit()


func _play_dir(prefix: String) -> void:
	# Plays prefix + "_" + direction, like "attack_down".
	if anim_player == null:
		print("%s: No anim_player, cannot play %s_%s" % [name, prefix, last_facing])
		return

	var candidates: Array[String] = []
	candidates.append("%s_%s" % [prefix, last_facing])

	# Common alias fallback between "die" and "death"
	if prefix == "die":
		candidates.append("death_%s" % last_facing)
	elif prefix == "death":
		candidates.append("die_%s" % last_facing)

	for anim_name in candidates:
		if anim_player.has_animation(anim_name):
			print("%s playing anim: %s" % [name, anim_name])
			anim_player.play(anim_name)
			return

	print("%s MISSING anims: %s | available: %s" % [
		name, str(candidates), str(anim_player.get_animation_list())
	])
