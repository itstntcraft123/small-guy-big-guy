extends Control

const COLUMNS := 5
const PER_PAGE := 25
const TOTAL_LEVELS := 50

var page := 0
var locked := false

@onready var grid: GridContainer = $MarginContainer/VBoxContainer/Grid
@onready var prev_btn: Button = $MarginContainer/VBoxContainer/HBoxContainer/Header/Previous
@onready var next_btn: Button = $MarginContainer/VBoxContainer/HBoxContainer/Header/Next
@onready var back_btn: Button = $MarginContainer/VBoxContainer/Back

func _ready() -> void:
	grid.columns = COLUMNS
	prev_btn.pressed.connect(func(): _set_page(page - 1))
	next_btn.pressed.connect(func(): _set_page(page + 1))
	back_btn.pressed.connect(_close_with_iris)
	_build_page()

func _close_with_iris() -> void:
	if locked:
		return
	locked = true
	IrisTransition.play_text(
		IrisTransition.origin_for(back_btn),
		"main menu", 
		close, 
		get_tree()
	)

func _set_page(p: int) -> void:
	@warning_ignore("integer_division")
	page = clampi(p, 0, (TOTAL_LEVELS - 1) / PER_PAGE)
	_build_page()

func _build_page() -> void:
	for c in grid.get_children():
		c.queue_free()
	var first := page * PER_PAGE + 1
	var last := mini(first + PER_PAGE - 1, TOTAL_LEVELS)
	for n in range(first, last + 1):
		var b := Button.new()
		b.text = str(n)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_on_level_pressed.bind(n, b))
		grid.add_child(b)
		
	prev_btn.disabled = page == 0
	next_btn.disabled = last >= TOTAL_LEVELS
	if grid.get_child_count() > 0:
		grid.get_child(0).grab_focus.call_deferred()
	
		
func _on_level_pressed(n: int, button: Button) -> void:
	if locked:
		return
	locked = true
	
	var from := get_viewport().get_mouse_position()
	if not button.get_global_rect().has_point(from):
		from = button.get_global_rect().get_center()
	
	Gamemgr.level = n - IrisTransition.LEVEL_OFFSET
	IrisTransition.play(from, _start_level, get_tree(), 0)

func _start_level() -> void:
	Save.delete_game_save() # delete positions
	Gamemgr.load_current_level()
	

func close() -> void:
	var p := get_parent()
	if p.has_method("unhide"):
		p.unhide()
	queue_free()
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not locked:
		get_viewport().set_input_as_handled()
		_close_with_iris()
