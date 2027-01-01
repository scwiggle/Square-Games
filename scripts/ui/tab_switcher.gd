@tool
extends Control

@export var current: int = 0: set = set_current
@export var do_transition: bool = true # does nothing yet

const INDICATOR_ANIM_EASE: Tween.EaseType = Tween.EASE_OUT
const INDICATOR_ANIM_TYPE: Tween.TransitionType = Tween.TRANS_EXPO
const INDICATOR_ANIM_DURATION: float = 0.25
const CONTENT_ANIM_EASE: Tween.EaseType = Tween.EASE_OUT
const CONTENT_ANIM_TYPE: Tween.TransitionType = Tween.TRANS_QUINT
const CONTENT_ANIM_DURATION: float = 0.125
const CONTENT_ANIM_WEIGHT: int = 32 # in pixels

signal current_changed(new_value: int, target_button: NodePath, target_tab: Control)

var indicator_tween: Tween
var content_tween: Tween
var previous: int

func handle_visibility() -> void:
	var target_tab: Control = self.get_child(current)
	for child: Control in self.get_children():
		child.hide()
		child.offset_transform_position.y = 0
		child.modulate.a = 1.0
	target_tab.show()

func set_current(new_value: int) -> void:
	# handle content
	if self.get_child_count() == 0:
		current = 0
		return
	previous = self.get_child(current).get_index()
	var clamped: int = clampi(new_value, 0, self.get_child_count() - 1)
	if current == clamped: return
	current = clamped
	if not do_transition: handle_visibility()
	var target_tab: Control = self.get_child(current)

	# handle titlebar
	%CurrentTabIcon.texture = target_tab.get_meta(&"icon")
	%CurrentTabTitle.text = target_tab.get_meta(&"title", "unnamed tab")

	# fire event
	current_changed.emit(
		current,
		target_tab.get_meta(&"button"),
		target_tab
	)

func _on_current_changed(_new_value: int, target_button: NodePath, target_tab: Control) -> void:
	# indicator anim
	if indicator_tween: indicator_tween.kill()
	indicator_tween = %TabIndicator.create_tween()
	indicator_tween.set_ease(INDICATOR_ANIM_EASE)
	indicator_tween.set_trans(INDICATOR_ANIM_TYPE)
	indicator_tween.tween_property(
		%TabIndicator,
		^"global_position:y",
		target_tab.get_node(target_button).global_position.y,
		INDICATOR_ANIM_DURATION
	)

	if not do_transition: return # epic guard

	# content anim
	if content_tween: content_tween.kill()
	content_tween = self.create_tween()
	content_tween.set_ease(CONTENT_ANIM_EASE)
	content_tween.set_trans(CONTENT_ANIM_TYPE)
	# set up variables
	var current_tab: Control = self.get_child(current)
	var previous_tab: Control = self.get_child(previous)
	# current tab
	content_tween.tween_property(
		previous_tab,
		^"offset_transform_position:y",
		CONTENT_ANIM_WEIGHT * ((float(current < previous) * 2) - 1),
		CONTENT_ANIM_DURATION
	)
	content_tween.parallel().tween_property(
		previous_tab,
		^"modulate:a",
		0.0,
		CONTENT_ANIM_DURATION
	)
	await content_tween.finished
	handle_visibility()
	# previous tab
	if content_tween: content_tween.kill()
	content_tween = self.create_tween()
	content_tween.set_ease(CONTENT_ANIM_EASE)
	content_tween.set_trans(CONTENT_ANIM_TYPE)
	current_tab.modulate.a = 0.0
	current_tab.offset_transform_position.y = CONTENT_ANIM_WEIGHT * (
		(float(current > previous) * 2) - 1
	)
	content_tween.tween_property(
		current_tab,
		^"offset_transform_position:y",
		0.0,
		CONTENT_ANIM_DURATION
	)
	content_tween.parallel().tween_property(
		current_tab,
		^"modulate:a",
		1.0,
		CONTENT_ANIM_DURATION
	)

func _ready() -> void:
	current_changed.connect(_on_current_changed)
