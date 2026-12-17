extends Node2D

@onready var heap_sort: HeapSort = $HeapSort
@onready var heap_tree: HeapTree = $HeapTree
@onready var array_view: ArrayView = $ArrayView
@onready var fireplace_array: ArrayView = $FireplaceArray

func _ready() -> void:
	heap_sort.array_changed.connect(on_array_changed)
	heap_tree.swap_requested.connect(on_swap_requested)
	heap_sort.swap_performed.connect(on_swap_performed)
	heap_sort.swap_undone.connect(on_swap_undone)
	heap_sort.finished.connect(SoundManager.play_all_correct)
	SettingsStartup.hinweise_geaendert.connect(func(_aus: bool) -> void: aktualisiere_partner())


func on_array_changed(items: Array[HeapItem], sorted_count: int) -> void:
	heap_tree.show_items(items, sorted_count, sinkende_kugel(), heap_sort.attributes)
	array_view.show_items(items, sorted_count, heap_sort.attributes)
	fireplace_array.show_items(items, sorted_count, heap_sort.attributes)
	aktualisiere_partner()


func sinkende_kugel() -> int:
	var state := heap_sort.state
	var index := heap_sort.get_current_index()
	if index < 0 or index >= state.heap_size or state.sift_target(index) == index:
		return -1
	return index


func aktualisiere_partner() -> void:
	var state := heap_sort.state
	var partner := -1
	if not SettingsStartup.hinweise_aus() and not heap_sort.is_finished() and HintLabel.all_nodes_valid(state):
		partner = state.heap_size - 1
	heap_tree.zeige_partner(partner)


func on_swap_requested(a: int, b: int) -> void:
	var result := heap_sort.manual_swap(a, b)
	match result:
		HeapSort.SwapResult.CORRECT:
			heap_tree.flash(a, b, Color(0.4, 1.0, 0.4))
		HeapSort.SwapResult.WRONG:
			heap_tree.flash(a, b, Color(1.0, 0.4, 0.4))
		HeapSort.SwapResult.REJECTED:
			heap_tree.flash(a, b, Color(1.0, 0.8, 0.3))


func on_swap_performed(_a: int, _b: int, _by_user: bool) -> void:
	if heap_sort.history.back().get("wrong", false):
		SoundManager.play_error()
	else:
		SoundManager.play_swap()


func on_swap_undone(_a: int, _b: int) -> void:
	SoundManager.play_swap()


func toggle_attribute(attribute: int) -> void:
	heap_sort.set_attribute_enabled(attribute, not heap_sort.is_attribute_enabled(attribute))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		heap_sort.step_forward()
	elif event.is_action_pressed("ui_left"):
		heap_sort.step_backward()
	elif event.is_action_pressed("ui_accept"):
		heap_sort.toggle_auto()
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		match key.keycode:
			KEY_1:
				toggle_attribute(HeapItem.Attribute.NUMBER)
			KEY_2:
				toggle_attribute(HeapItem.Attribute.SIZE)
			KEY_3:
				toggle_attribute(HeapItem.Attribute.COLOR)
