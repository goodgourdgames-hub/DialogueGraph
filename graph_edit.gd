@tool 
extends GraphEdit

var clipboard : Array[GraphNode] = []
var selected : Array[StringName] = []
var uniqueNum = 0

func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	print("connect request from " + from_node + "." + str(from_port) + " to " + to_node + "." + str(to_port) )
	for connection in connections :
		if connection["from_node"] == from_node && connection["from_port"] == from_port: disconnect_node(from_node, from_port, connection["to_node"], connection["to_port"])
	connect_node(from_node, from_port, to_node, to_port)
	
	var fromNode = get_node(from_node as String)
	if fromNode is PCBlockControl :
		var opt = fromNode.get_child(fromNode.get_output_port_slot(from_port))
		if opt is PCOptionControl :
			opt.Next = to_node.validate_node_name()
	elif fromNode is NPCBlockControl :
		fromNode.Next = to_node.validate_node_name()


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	print("disconnect request from " + from_node + "." + str(from_port) + " to " + to_node + "." + str(to_port) )
	disconnect_node(from_node, from_port, to_node, to_port) 


func _on_delete_nodes_request(nodes: Array[StringName]) -> void:
	for child in get_children() :
		if nodes.find(child.name) > -1 : 
			_on_node_deselected(child)
			child.queue_free()


func _on_copy_nodes_request() -> void:
	var children = get_children()
	for s in selected :
		for child in children :
			var copy = child.duplicate()
			if child.name == s : clipboard.append(copy)


func _on_cut_nodes_request() -> void:
	_on_copy_nodes_request()
	_on_delete_nodes_request(selected)
	selected.clear()
	return


func _on_paste_nodes_request() -> void:
	for n in clipboard :
		add_child(n)
		n.set_global_position(n.global_position + Vector2(20,20), true) 
	clipboard.clear()

func _on_node_selected(node: Node) -> void:
	selected.append(node.name)


func _on_node_deselected(node: Node) -> void:
	var idx = selected.find(node.name)
	if idx > -1 : selected.remove_at(idx)
