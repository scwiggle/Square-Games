@tool
extends Control

@export var current: int = 0: set = set_current

func set_current(new_value: int) -> void:
	# handle content
	if self.get_child_count() == 0:
		current = 0
		return
	current = clampi(new_value, 0, self.get_child_count() - 1)
	for child: Control in self.get_children():
		child.hide()
	var target_tab: Control = self.get_child(current)
	target_tab.show()

	# handle titlebar
	%CurrentTabIcon.texture = target_tab.get_meta(&"icon")
	%CurrentTabTitle.text = target_tab.get_meta(&"title")
