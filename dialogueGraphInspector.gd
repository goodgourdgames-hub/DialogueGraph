@tool 
extends EditorInspectorPlugin

func _can_handle(object):
	return object is DialogueGraph


func _parse_property(object, type, name, hint_type, hint_string, usage_flags, wide):
	match name :
		"resource_path" : return false
		_: return true
