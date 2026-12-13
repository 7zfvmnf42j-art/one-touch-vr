@tool
extends EditorPlugin

var quest_export_plugin: EditorExportPlugin

func _enter_tree() -> void:
	quest_export_plugin = preload("res://addons/quest_manifest/quest_export_plugin.gd").new()
	add_export_plugin(quest_export_plugin)
	print("One Touch: Quest Android manifest export plugin loaded.")

func _exit_tree() -> void:
	if quest_export_plugin:
		remove_export_plugin(quest_export_plugin)
		quest_export_plugin = null
