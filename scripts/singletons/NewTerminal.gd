extends Control

var history: PackedStringArray = []
var history_cursor: int = 0;

signal line_entered(string: String)

func print_console(string: String) -> void:
	%Output.text += string

func _init() -> void:
	self.visible = false

func _ready() -> void:
	%InputField.text_submitted.connect(func(text: String) -> void:
		history.insert(0, text)
		%InputField.text = ""
		line_entered.emit(text)
	)
	print_console("Welcome to Square Games. Type \"help\" to see all commands.\n")

func _input(event: InputEvent) -> void:
	if event.is_echo(): return
	if event.is_action_pressed("open_terminal"):
		self.visible = !self.visible
		%InputField.edit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		if history_cursor == len(history) - 1: return
		if history_cursor == 0:
			history.insert(0, %InputField.text)
		history_cursor = min(history_cursor + 1, len(history) - 1)
		%InputField.text = history[history_cursor]
	elif event.is_action_pressed("ui_down"):
		if history_cursor == 0: return
		history_cursor = max(history_cursor - 1, 0)
		%InputField.text = history[history_cursor]
		if history_cursor == 0:
			history.remove_at(0)
