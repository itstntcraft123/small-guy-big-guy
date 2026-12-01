extends Control

@export var visual_page: PackedScene
@export var controls_page: PackedScene
@export var save_page: PackedScene
@export var debug_page: PackedScene

var _closing := false
var _last_button: Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _closing and %Back.is_visible_in_tree():
		get_viewport().set_input_as_handled()
		_exit_with_iris(%Back)

func exit() -> void:
	Save.save_cfg()
	get_parent().unhide()
	queue_free()

func _ready() -> void:
	Save.load_cfg()

func _on_select_menu_button_selected(item: Control) -> void:
	if _closing:
		return
	match item.name:
		"Visual": 
			_open(visual_page, item)
		"Controls":
			_open(controls_page, item)
		"Save":
			_open(save_page, item)
		"Debug":
			_open(debug_page, item)
		"Back":
			if get_parent().name == &"MainMenu":
				_exit_with_iris(item)
			else:
				exit()
		
func _open(scene: PackedScene, button: Control) -> void:
	_last_button = button
	add_child(scene.instantiate())
	$MarginContainer.hide()

func unhide() -> void:
	$MarginContainer.show()
	if is_instance_valid(_last_button):
		_last_button.grab_focus()

func _exit_with_iris(button: Control) -> void:
	if _closing:
		return
	_closing = true
	IrisTransition.play_text(
		IrisTransition.origin_for(button),
		"main menu", 
		exit, 
		get_tree()
	)
	
