extends Node
class_name ExampleModule

## Example starter script for a reusable module.
## Replace this example class and API with the module's actual purpose.

signal example_value_changed(new_value: int)

var _example_value: int = 0


func get_example_value() -> int:
	return _example_value


func set_example_value(value: int) -> void:
	if _example_value == value:
		return

	_example_value = value
	example_value_changed.emit(_example_value)
