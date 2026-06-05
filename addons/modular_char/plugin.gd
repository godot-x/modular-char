@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_custom_type(
		"ModularChar",
		"Node2D",
		load("res://addons/modular_char/scripts/modular_char.gd"),
		preload("res://addons/modular_char/icon.png")
	)


func _exit_tree() -> void:
	remove_custom_type("ModularChar")
