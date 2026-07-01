@tool
class_name StartBlock extends GraphNode

func addKey() : 
	var newKey = TextEdit.new()
	newKey.custom_minimum_size.y = 30
	add_child(newKey)
	set_slot_enabled_right(get_child_count() - 1, true)
