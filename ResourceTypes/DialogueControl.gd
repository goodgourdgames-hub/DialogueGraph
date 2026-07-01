
class_name DialogueControl extends Control

enum StateTypes{NPC, ROOM}

@export_category("Dialogue")
@export var textSpeed = 0.01

var graph : DialogueGraph
var current: DialogueBlock

func _ready() -> void:
	get_tree().paused = true
	Input.mouse_mode = Settings.pausedMouseMode

func next() :
	if current is NPCBlock : 
		displayNext(current.Next)
	
func displayNext(uID : StringName) :	
	clearPCOptions()
	if graph.DialogueNodes.keys().find(uID) > -1 : 
		var block = graph.DialogueNodes.get_or_add(uID)
		if block is NPCBlock : displayNPCLine(uID)
		elif block is PCOptionsBlock : displayPCOptions(uID)
		elif block == null : exitDialogue()
	else : 
		exitDialogue()

func startDialogue(key : String) :
	displayNext(graph.StartBlocks[key])
	
func displayNPCLine(uID : StringName) :
	current = graph.DialogueNodes[uID]
	%"NPC Name".text = current.NPCKey
	
	%Next.hide()
	%DialogueSeparator.hide()
	%Typing.play(randf_range(0.0, 30.0))	
	for i in current.Text.length() :
		%NPCDialogue.text = current.Text.substr(0, i+1)
		await get_tree().create_timer(textSpeed).timeout
	%Typing.stop()
	%Next.show()
		
func displayPCOptions(uID : StringName) :
	%Next.hide()
	%DialogueSeparator.show()
	var current = graph.DialogueNodes[uID] as PCOptionsBlock
	for option : PCOption in current.Options :		
		if option.Eval() : 
			var newOptionButton = Button.new()
			newOptionButton.text = option.Text
			newOptionButton.pressed.connect(func():displayNext(option.Next))
			for modifier in option.StateModifiers : 
				newOptionButton.pressed.connect(modifier.Eval)
			%"PC Options".add_child(newOptionButton)

func clearPCOptions() :
	for n in %"PC Options".get_children() :
		n.queue_free()

func exitDialogue() :
	var uiNodes = get_tree().get_nodes_in_group("UI")
	if uiNodes.size() < 1 || uiNodes.size() == 1 && uiNodes.find(self) != -1: 
		Input.mouse_mode = Settings.playMouseMode
		get_tree().paused = false

	self.queue_free()
