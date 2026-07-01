class_name PCOption extends Resource 

@export var Conditions : Array[Condition]
@export var StateModifiers : Array[StateModification]
@export var Text : String
@export var Next : StringName

func Eval() :
	for c in Conditions :
		if c.Eval(): return true
	return Conditions.size() == 0
