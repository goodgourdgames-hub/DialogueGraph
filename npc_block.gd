@tool 
class_name NPCBlockControl extends GraphNode

var Next : StringName

func loadBlock(block : NPCBlock) :
	$HBoxContainer/TextEdit.text = block.NPCKey
	$HBoxContainer2/TextEdit.text = block.Text
	Next = block.Next

func pack() -> NPCBlock :
	var block = NPCBlock.new()
	block.NPCKey = $HBoxContainer/TextEdit.text
	block.Text = $HBoxContainer2/TextEdit.text
	block.Next = Next.validate_node_name()
	return block
