@tool 
class_name PCOptionControl extends MarginContainer

var condition = preload("res://addons/DialogueGraph/condition.tscn")
var modifier = preload("res://addons/DialogueGraph/modifier.tscn")

var Next : StringName

func loadOption(opt : PCOption) : 
	$MarginContainer/VBoxContainer/Dialogue/TextEdit.text = opt.Text
	Next = opt.Next
	
	for c in opt.Conditions :
		var newCondition = addCondition()
		
	for c in opt.StateModifiers :
		addModifier(c.SignalName)
		
	
func packOption() -> PCOption :
	var opt = PCOption.new()
	opt.Text = $MarginContainer/VBoxContainer/Dialogue/TextEdit.text 
	opt.Next = Next.validate_node_name()
	
	for c in %Conditions.get_children() :
		opt.Conditions.append(Condition.new())
		#todo : finish
	for m in %Modifiers.get_children() :
		var modifier = StateModification.new()
		modifier.SignalName = m.SignalNameNode.text
		opt.StateModifiers.append(modifier)
		#todo : finish	
	return opt

func addCondition():
	var newCondition = condition.instantiate()
	%Conditions.add_child(newCondition)
	return newCondition

func addModifier(signalName : StringName = ""):
	var newModifier = modifier.instantiate()
	newModifier.SignalNameNode.text = signalName
	%Modifiers.add_child(newModifier)
	
