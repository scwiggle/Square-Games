extends Control

func set_current_tab(index: int) -> void:
	%Content.current = index

func _ready() -> void:
	for button: Button in %NavBar.find_children("*", "Button"):
		if not button.get_meta(&"is_tab_button", false): continue
		button.button_down.connect(
			set_current_tab.bind(button.get_meta(&"tab_id", 0))
		)
		button.pressed.connect(
			set_current_tab.bind(button.get_meta(&"tab_id", 0))
		)
