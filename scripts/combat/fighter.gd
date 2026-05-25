class_name Fighter
extends CharacterBody2D

signal hp_changed(current: int, max_hp: int)
signal died

@export var stats: CombatStats
@export var anim: AnimationPlayer
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox

var hp: int
var facing: Vector2 = Vector2.DOWN

var _invulnerable := false
var _dead := false

func _ready() -> void:
	hp = stats.max_hp
	hp_changed.emit(hp, stats.max_hp)

	# Tell the hitbox how much damage we do
	hitbox.damage = stats.damage

	# When our hurtbox says “I got hit!”, we handle it here
	hurtbox.got_hit.connect(_on_got_hit)

func _on_got_hit(incoming: Hitbox) -> void:
	# Don’t hurt yourself, and don’t get hit during invulnerability
	if _dead or _invulnerable:
		return
	if incoming.owner_fighter == self:
		return

	take_damage(incoming.damage)

func take_damage(amount: int) -> void:
	hp -= amount
	hp_changed.emit(hp, stats.max_hp)

	if hp <= 0:
		die()
		return

	# play hurt + a tiny “no more hits for a moment” timer
	_invulnerable = true
	_play_hurt_animation()
	await get_tree().create_timer(0.25).timeout
	_invulnerable = false

func die() -> void:
	if _dead:
		return
	_dead = true
	if anim:
		anim.play("die")
	died.emit()
	# optionally queue_free after animation:
	# await get_tree().create_timer(0.4).timeout
	# queue_free()

func _play_hurt_animation() -> void:
	if not anim:
		return
	anim.play(_dir_anim("hurt"))

func play_attack() -> void:
	if _dead or not anim:
		return
	anim.play(_dir_anim("attack"))

func _dir_anim(base: String) -> String:
	# converts facing -> "attack_up", "hurt_left", etc
	if absf(facing.x) > absf(facing.y):
		return "%s_%s" % [base, ("right" if facing.x > 0.0 else "left")]
	else:
		return "%s_%s" % [base, ("down" if facing.y > 0.0 else "up")]
