@tool
extends EditorPlugin

var dock
var inspector
func _enter_tree() -> void:
	var dockScene = preload("res://addons/DialogueGraph/dialogue_map_plugin.tscn").instantiate()
	dock = EditorDock.new()
	dock.add_child(dockScene)
	dock.title = "Dialogue Graph"
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	add_dock(dock)
	
	inspector = preload("res://addons/DialogueGraph/dialogueGraphInspector.gd").new()
	add_inspector_plugin(inspector)
	
func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()
	remove_inspector_plugin(inspector)
