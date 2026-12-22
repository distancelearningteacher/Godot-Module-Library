extends RefCounted
class_name ExampleConnector

## Example starter connector.
## Connectors coordinate public capabilities; they should not own module data.


func connect_capabilities(source: Object, destination: Object) -> bool:
	if source == null or destination == null:
		push_warning("ExampleConnector: source and destination are required.")
		return false

	# Add capability checks and signal/method wiring here.
	return true
