@abstract extends CanvasLayer
class_name StateUpdateOverlay
signal finished

@abstract func display(state: GameStateView, event: StringName, event_data: Dictionary) -> void
