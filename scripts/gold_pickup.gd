extends Interactable
class_name GoldPickup

@onready var run_manager: RunManager = get_tree().get_first_node_in_group("run_manager")

func _ready() -> void:
	if run_manager:
		run_manager.register_item()

func _exit_tree() -> void:
	# called when queue_free removes it
	if run_manager:
		run_manager.unregister_item()

func interact(_who: Node) -> void:
	queue_free()
