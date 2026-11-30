class_name OptionsPage
extends Control

var _last_button: Control

func close() -> void:
	Save.save_cfg()
	get_parent().unhide()
	queue_free()

func _open(scene: PackedScene, button: Control) -> void:
	_last_button = button
	add_child(scene.instantiate())
	$MarginContainer.hide()

func unhide() -> void:
	$MarginContainer.show()
	if is_instance_valid(_last_button):
		_last_button.grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and $MarginContainer.is_visible_in_tree():
		get_viewport().set_input_as_handled()
		close()
