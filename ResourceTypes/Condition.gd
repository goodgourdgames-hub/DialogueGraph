class_name Condition extends Resource 

@export var StateType : DialogueControl.StateTypes
@export var StateKey : String
@export var Property : String
@export var PropertyValue : String

func Eval() -> bool : 
	
	return true
	#match StateType:
		#DialogueControl.StateTypes.NPC:
			#var state = NPCStates.getNpcState(StateKey)
			#if state == null : return false
			#
			#var value = state.get(Property)
			#var expectedValue = str_to_var(PropertyValue)
			#return value == expectedValue
			#
		#DialogueControl.StateTypes.ROOM:
			#return true
		#_:
			#return true
