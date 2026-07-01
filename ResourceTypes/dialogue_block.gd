extends Control

@onready var Name = %Name
@onready var Dialogue = %Dialogue

func setDialogue(characterName : String, dialogue : String) :
	Name.text = characterName + ":"
	Dialogue.text = dialogue
