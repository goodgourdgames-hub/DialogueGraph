@tool 
class_name PCBlockControl extends GraphNode

const option = preload("res://addons/DialogueGraph/pc_option.tscn")

func addNewOption() : addOption(PCOption.new())

func addOption(opt : PCOption) :
	var newOption = option.instantiate()
	newOption.loadOption(opt)
	add_child(newOption)
	set_slot_enabled_right(newOption.get_index(), true)
	return newOption

func pack() -> PCOptionsBlock :
	var block = PCOptionsBlock.new()
	
	for child in get_children() :
		if child is PCOptionControl :
			var opt = child.packOption()
			block.Options.append(opt)
	#
	#for port in range(0, get_output_port_count()-1, 1) :
		#var slot = get_output_port_slot(port)
		#var opt = get_child(slot)
		#if opt is PCOptionControl :
			#block.Options.append(opt.packOption())
			
	return block
