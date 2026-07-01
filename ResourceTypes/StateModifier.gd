class_name StateModification extends Resource 

@export var SignalName : StringName

func Eval(): 
	if DialogueManager.has_signal(SignalName) :
		DialogueManager.emit_signal(SignalName)
