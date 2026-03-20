extends Button

@onready var button: Button = $"."
var bool_test: bool = false

func _ready() -> void:
	button.text = str(bool_test)

## Test to confirm smallest lines possible to flip boolean
## instead of using code like below that is commented
func _on_pressed() -> void:
	bool_test = not bool_test
	button.text = str(bool_test)
	
#if bool_test == true:
#	bool_test = false
#else:
#	bool_test = true

## Another cool one-lin if / else trick:
## target = null if target_dead else get_nearest_target(target)
