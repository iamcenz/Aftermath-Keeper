extends Node
class_name RunManager

var items_left := 0
var mobs_left := 0

func register_item() -> void:
	items_left += 1
	_print_status()

func unregister_item() -> void:
	items_left -= 1
	_print_status()
	_check_win()

func register_mob() -> void:
	mobs_left += 1
	_print_status()

func unregister_mob() -> void:
	mobs_left -= 1
	_print_status()
	_check_win()

func _print_status() -> void:
	print("Items left:", items_left, " | Mobs left:", mobs_left)

func _check_win() -> void:
	if items_left <= 0 and mobs_left <= 0:
		print("LEVEL CLEARED!")
