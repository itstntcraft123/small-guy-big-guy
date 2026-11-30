extends Control

@export var new_backup_scene: PackedScene
@export var backup_scene: PackedScene
var index := 0:
	set(value):
		var children := %BackupsList.get_children()
		if index < children.size():
			children[index].add_theme_stylebox_override("panel", regular_stylebox)
		index = value
		if index < children.size():
			children[index].add_theme_stylebox_override("panel", focused_stylebox)
			%ScrollContainer.ensure_control_visible(children[index])
@export var focused_stylebox: StyleBox
@export var regular_stylebox: StyleBox
var backups_list := Save.list_backups()

func exit() -> void:
	$"../MarginContainer".show()
	$"../%Backups".grab_focus()
	queue_free()

func _input(event: InputEvent) -> void:
	var dir = -1 if event.is_action_pressed("ui_up") else int(event.is_action_pressed("ui_down"))
	if dir != 0:
		index = wrapi(index + dir, 0, %BackupsList.get_children().size())
	
	if event.is_action_pressed("click"):
		var hovered := get_viewport().gui_get_hovered_control()
		var children := %BackupsList.get_children()
		for i in range(children.size()):
			if children[i].is_ancestor_of(hovered):
				index = i
				break

func _ready() -> void:
	reload()

func reload() -> void:
	for child in %BackupsList.get_children():
		%BackupsList.remove_child(child)
		child.queue_free()
	backups_list = Save.list_backups()
	for backup in backups_list:
		var inst_scene := backup_scene.instantiate()
		inst_scene.get_node(^"%Name").text = backup.get("name", "Backup")
		var date := Time.get_datetime_dict_from_unix_time(backup.get("unix", 0) + Time.get_time_zone_from_system().bias * 60)
		inst_scene.get_node(^"%Date").text = "%s %d, %d at %d:%s %s" % [
			["Jan.", "Feb.", "Mar.", "Apr.", "May", "June", "July", "Aug.", "Sep.", "Oct.", "Nov.", "Dec."][date.month - 1],
			date.day,
			date.year,
			date.hour % 12 if date.hour > 0 else 12,
			str(date.minute).pad_zeros(2),
			"pm" if date.hour > 11 else "am"
		]
		var parameters: Label = inst_scene.get_node(^"%Parameters")
		parameters.text = ""
		if backup.get("config"):
			parameters.text += "Config\n"
		if backup.get("game"):
			parameters.text += "Game Progress\n"
		if backup.get("level"):
			parameters.text += "Level Progress"
		%BackupsList.add_child(inst_scene)
	index = 0

func _on_options_list_button_selected(item: Control) -> void:
	match item.name:
		"Back":
			exit()
		"Load":
			if index < backups_list.size():
				Save.load_backup(backups_list[index])
		"Create":
			add_child(new_backup_scene.instantiate())
			$MarginContainer.hide()
