@tool
extends Control

const offsetIncrement = Vector2(-1000,0)
const PCOptionsBlockPath = preload("res://addons/DialogueGraph/pc_block.tscn")
const PCOptionBlock = preload("res://addons/DialogueGraph/pc_option.tscn")
const NPCBlockPath = preload("res://addons/DialogueGraph/npc_block.tscn")
const StartBlockPath = preload("res://addons/DialogueGraph/start_dictionary.tscn")

@onready var graphSpace = %GraphEdit
var startBlock : GraphNode
var currentFile = "" :
	set(new_value) :
		currentFile = new_value
		%Filename.text = currentFile
		
var graph : DialogueGraph
var offset = Vector2(100,100)


func _ready() -> void:
	graphSpace.add_valid_connection_type(0,0)
	graph = DialogueGraph.new()

#region FileMenu
func file(id : int) :
	match id:
		0: 
			clearGraphSpace()
			currentFile = ""
			%Add.set_item_disabled(2, false)
		1: initiateLoad()
		2: saveCurrent()
		3: saveNew()

func clearGraphSpace() :	
	graph = DialogueGraph.new()
	%Add.set_item_disabled(2, false)
	for child in graphSpace.get_children() : 
		if child is GraphNode : child.free()
	
#region loading
func initiateLoad() :
	var fileExplorer = $FileDialog
	fileExplorer.set_file_mode(FileDialog.FileMode.FILE_MODE_OPEN_FILE)
	
	if fileExplorer.files_selected.is_connected(saveFile) : fileExplorer.file_selected.disconnect(saveFile)
	if !fileExplorer.file_selected.is_connected(loadFile) : fileExplorer.file_selected.connect(loadFile, CONNECT_ONE_SHOT)
	fileExplorer.add_filter("*.tres")
	fileExplorer.popup_centered()
	
func loadFile(path : String) :
	if currentFile != "" : saveCurrent()
	clearGraphSpace()
	currentFile = path
	print("load " + path)
	var file = load(path)
	
	if file is DialogueGraph : 
		graph = DialogueGraph.new()
		unpackGraph(file)
	
	file.close()
	
func unpackGraph(g : DialogueGraph):
	graph = g
	for key in g.DialogueNodes.keys() :
		unpackBlock(key)
	
	for key in g.DialogueNodes.keys() :
		connectNext(key)
	
	startBlock = null
	if g.StartBlocks.size() > 0 :
		startBlock = StartBlockPath.instantiate()
		graphSpace.add_child(startBlock)
		for key in g.StartBlocks.keys() :	
			var t = TextEdit.new()
			t.text = key
			startBlock.add_child(t)	
			t.custom_minimum_size.y = 30
			var slot = startBlock.get_child_count() - 1
			startBlock.set_slot_enabled_right(slot, true)
			graphSpace.connect_node(startBlock.name, slot - 1, g.StartBlocks[key], 0)
			%Add.set_item_disabled(2, true)
	else : %Add.set_item_disabled(2, false)		
	graphSpace.arrange_nodes()

func unpackBlock(uID : StringName):
	var node : Node
	var block = graph.DialogueNodes.get_or_add(uID)
	if block is PCOptionsBlock :
		node = PCOptionsBlockPath.instantiate()
		for opt : PCOption in block.Options:
			var optNode = node.addOption(opt) 
		
	elif block is NPCBlock :
		node = NPCBlockPath.instantiate()
		node.loadBlock(block)

	node.name = uID
	graphSpace.add_child(node)
	
func connectNext(uID : StringName) :
	var block = graph.DialogueNodes[uID]
	if block is NPCBlock : 
		graphSpace.connect_node(uID, 0, block.Next, 0)
	elif block is PCOptionsBlock :
		var ports = 0
		for opt in block.Options :
			if opt.Next != null : 
				graphSpace.connect_node(uID, ports, opt.Next, 0)
				ports += 1
#endregion	

#region save
func saveFile(path : String) : 	
	print("save " + path)
	var err = ResourceSaver.save(packGraph(), path)
	if err != null && err != 0 : print("Failed to save. Error: " + str(err))

func saveCurrent() : 
	if currentFile != "" : saveFile(currentFile)
	else : saveNew()

func saveNew() :
	var fileExplorer = $FileDialog
	fileExplorer.set_file_mode(FileDialog.FileMode.FILE_MODE_SAVE_FILE)
	
	if fileExplorer.files_selected.is_connected(loadFile) : fileExplorer.file_selected.disconnect(loadFile)
	if !fileExplorer.file_selected.is_connected(saveFile) : fileExplorer.file_selected.connect(saveFile, CONNECT_ONE_SHOT)	
	fileExplorer.popup_centered()
	
func packGraph() -> DialogueGraph : 
	var g = DialogueGraph.new()
	for child in graphSpace.get_children() : 
		if child is NPCBlockControl || child is PCBlockControl : packBlock(child, g)

	if startBlock != null :
		var startDict = graphSpace.get_connection_list_from_node(startBlock.name)
		for connection : Dictionary in startDict :
			if connection["from_node"] == startBlock.name :
				g.StartBlocks[startBlock.get_child(startBlock.get_output_port_slot(connection["from_port"])).text] = connection["to_node"].validate_node_name()
	return g
	
func packBlock(node : GraphNode, g : DialogueGraph) :
	var block = node.pack()				
	node.name = node.name.validate_node_name()
	g.DialogueNodes[node.name] = block
	return node.name
#endregion

#endregion

#region AddMenu

func addBlock(id : int) :
	var newBlock : GraphNode
	match id:
		0: 
			newBlock = NPCBlockPath.instantiate()
			currentFile = ""
			print("Add NPC Block")
		1: 
			newBlock = PCOptionsBlockPath.instantiate()
			print("Add NPC Block")
		2:
			print("Add Start Block")
			newBlock = StartBlockPath.instantiate()
			startBlock = newBlock
			%Add.set_item_disabled(id, true)
			
			
	newBlock.position_offset = offset 
	graphSpace.add_child(newBlock)
#endregion

#region warning
#todo: implement
#endregion
