class_name HeapSort
extends Node

signal array_changed(items: Array[HeapItem], sorted_count: int)
signal swap_performed(a: int, b: int, by_user: bool)
signal swap_undone(a: int, b: int)
signal auto_play_changed(running: bool)
signal attributes_changed(attributes: int)
signal phase_changed(phase: int)
signal hint_changed(hint: String)
signal limits_changed(moves: int, max_moves: int, errors: int, max_errors: int)
signal limit_reached(reason: String)
signal finished

enum SwapResult { REJECTED, WRONG, CORRECT }

const MAX_NODES := 15
const MAX_RANK := 15
const MAX_NUMBER := 99

@export_group("Attributes")
@export var use_numbers: bool = true:
	set(value):
		use_numbers = value
		on_attribute_property_changed()
@export var use_sizes: bool = false:
	set(value):
		use_sizes = value
		on_attribute_property_changed()
@export var use_colors: bool = false:
	set(value):
		use_colors = value
		on_attribute_property_changed()

@export_group("Data")
@export var load_on_ready: bool = true
@export_range(1, 15) var node_count: int = 7
@export var custom_numbers: String = ""
@export var custom_sizes: String = ""
@export var custom_colors: String = ""

@export_group("Playback")
@export var step_interval: float = 0.8

@export_group("Challenge")
@export var challenge_mode: bool = true

@export_group("Level")
@export var level_mode: bool = false
@export_range(1, 12) var level_number: int = 1
@export var level_name: String = ""
@export var max_moves: int = -1
@export var max_errors: int = -1
@export var allow_auto_play: bool = false

@export_group("")

var attributes: int = HeapItem.Attribute.NUMBER
var initialized: bool = false
var refresh_locked: bool = false
var initial_items: Array[HeapItem] = []
var state: HeapSortState
var history: Array[Dictionary] = []
var timer: Timer
var auto_running: bool = false

var moves_used: int = 0
var errors_used: int = 0
var required_moves: int = 0
var move_limit: int = 0
var error_limit: int = 0
var limit_locked: bool = false


func _ready() -> void:
	attributes = compute_attributes()
	state = HeapSortState.create(initial_items, attributes)
	timer = Timer.new()
	timer.one_shot = false
	timer.timeout.connect(on_timer)
	add_child(timer)
	initialized = true
	reset_limits()
	SettingsStartup.fehlerlimit_geaendert.connect(func(_aus: bool) -> void: aktualisiere_fehlerlimit())
	if load_on_ready:
		load_from_inspector.call_deferred()


func set_node_count(count: int) -> void:
	if level_mode:
		return
	var amount := clampi(count, 1, MAX_NODES)
	build_items(random_unique(amount, MAX_NUMBER), random_unique(amount, MAX_RANK), random_unique(amount, MAX_RANK))


func load_from_inspector() -> void:
	if level_mode:
		load_fixed_level()
		return
	var numbers := parse_field(custom_numbers, "custom_numbers", false)
	var sizes := parse_field(custom_sizes, "custom_sizes", true)
	var colors := parse_field(custom_colors, "custom_colors", true)
	var amount := clampi(node_count, 1, MAX_NODES)
	for candidate in [numbers, sizes, colors]:
		if not candidate.is_empty():
			amount = candidate.size()
			break
	numbers = fit_or_random(numbers, amount, MAX_NUMBER, "custom_numbers")
	sizes = fit_or_random(sizes, amount, MAX_RANK, "custom_sizes")
	colors = fit_or_random(colors, amount, MAX_RANK, "custom_colors")
	build_items(numbers, sizes, colors)


func parse_field(text: String, field_name: String, is_rank: bool) -> Array[int]:
	var parsed := parse_ints(text)
	if text.strip_edges().is_empty():
		return parsed
	var valid := not parsed.is_empty() and parsed.size() <= MAX_NODES
	if valid and is_rank:
		for value in parsed:
			if value < 1 or value > MAX_RANK:
				valid = false
	if not valid:
		push_warning("HeapSort: %s is invalid and was ignored" % field_name)
		parsed.clear()
	return parsed


func fit_or_random(values: Array[int], amount: int, maximum: int, field_name: String) -> Array[int]:
	if values.size() == amount:
		return values
	if not values.is_empty():
		push_warning("HeapSort: %s needs %d values, random values are used" % [field_name, amount])
	return random_unique(amount, maximum)


func set_custom_numbers(text: String) -> bool:
	if level_mode:
		return false
	var parsed := parse_ints(text)
	if parsed.is_empty() or parsed.size() > MAX_NODES:
		return false
	build_items(parsed, random_unique(parsed.size(), MAX_RANK), random_unique(parsed.size(), MAX_RANK))
	return true


func set_custom_sizes(text: String) -> bool:
	return replace_ranks(text, true)


func set_custom_colors(text: String) -> bool:
	return replace_ranks(text, false)


func set_attribute_enabled(attribute: int, enabled: bool) -> bool:
	if level_mode:
		return false
	var updated := attributes | attribute if enabled else attributes & ~attribute
	if updated == 0:
		return false
	refresh_locked = true
	use_numbers = HeapItem.has_attribute(updated, HeapItem.Attribute.NUMBER)
	use_sizes = HeapItem.has_attribute(updated, HeapItem.Attribute.SIZE)
	use_colors = HeapItem.has_attribute(updated, HeapItem.Attribute.COLOR)
	refresh_locked = false
	refresh_attributes()
	return true


func compute_attributes() -> int:
	var mask := 0
	if use_numbers:
		mask |= HeapItem.Attribute.NUMBER
	if use_sizes:
		mask |= HeapItem.Attribute.SIZE
	if use_colors:
		mask |= HeapItem.Attribute.COLOR
	return mask if mask != 0 else HeapItem.Attribute.NUMBER


func on_attribute_property_changed() -> void:
	if initialized and not refresh_locked:
		refresh_attributes()


func refresh_attributes() -> void:
	var updated := compute_attributes()
	if updated == attributes:
		return
	pause_auto()
	attributes = updated
	load_state()
	attributes_changed.emit(attributes)


func is_attribute_enabled(attribute: int) -> bool:
	return HeapItem.has_attribute(attributes, attribute)


func reset() -> void:
	pause_auto()
	load_state()


func load_state() -> void:
	history.clear()
	state = HeapSortState.create(initial_items, attributes)
	reset_limits()
	emit_changed()


func get_items() -> Array[HeapItem]:
	var copied: Array[HeapItem] = []
	copied.assign(state.items)
	return copied


func get_keys() -> Array[int]:
	var keys: Array[int] = []
	for item in state.items:
		keys.append(item.key(attributes))
	return keys


func get_sorted_count() -> int:
	return state.get_sorted_count()


func get_heap_size() -> int:
	return state.heap_size


func get_current_index() -> int:
	return state.current


func is_sorted(index: int) -> bool:
	return index >= state.heap_size


func is_finished() -> bool:
	return state.phase == HeapSortState.Phase.DONE


func can_undo() -> bool:
	return not limit_locked and not history.is_empty()


func is_auto_running() -> bool:
	return auto_running


func get_next_swap() -> Vector2i:
	return state.copy().advance()


func step_forward() -> bool:
	if level_mode and not allow_auto_play:
		return false
	if limit_locked or is_finished():
		return false
	var before := state.copy()
	var pair := state.advance()
	history.append({"state": before, "pair": pair, "wrong": false})
	if pair != HeapSortState.NO_SWAP:
		if challenge_mode:
			moves_used += 1
		swap_performed.emit(pair.x, pair.y, false)
	after_change()
	check_limits()
	return true


func step_backward() -> bool:
	if limit_locked or history.is_empty():
		return false
	pause_auto()
	var entry: Dictionary = history.pop_back()
	state = entry["state"]
	var pair: Vector2i = entry["pair"]
	if pair != HeapSortState.NO_SWAP:
		if challenge_mode:
			moves_used = maxi(0, moves_used - 1)
		swap_undone.emit(pair.x, pair.y)
	emit_changed()
	return true


func manual_swap(a: int, b: int) -> SwapResult:
	if limit_locked or is_finished():
		return SwapResult.REJECTED

	if a == b or a < 0 or b < 0:
		return SwapResult.REJECTED

	if a >= state.items.size() or b >= state.items.size():
		return SwapResult.REJECTED

	var preferred := Vector2i(a, b) if level_mode else HeapSortState.NO_SWAP

	var preview := state.copy()
	var expected := preview.advance(preferred)

	var matches := (
		(expected.x == a and expected.y == b)
		or
		(expected.x == b and expected.y == a)
	)
	var gueltig := matches or lokal_richtig(a, b)
	# Manuelles Rueckgaengigmachen
	if not history.is_empty():
		var last_entry: Dictionary = history.back()
		var last_pair: Vector2i = last_entry["pair"]
		var same_pair := (
			(last_pair.x == a and last_pair.y == b)
			or
			(last_pair.x == b and last_pair.y == a)
		)
		var last_was_wrong: bool = last_entry.get("wrong", false)
		if same_pair and (last_was_wrong or not gueltig):
			if step_backward():
				return SwapResult.CORRECT
	if a >= state.heap_size or b >= state.heap_size:
		return SwapResult.REJECTED
	pause_auto()
	var before := state.copy()
	if matches:
		state.advance(preferred)
	else:
		state.swap_items(a, b)
		state.restart_heapify()
	if challenge_mode:
		moves_used += 1
		if not gueltig:
			errors_used += 1
	history.append({
		"state": before,
		"pair": Vector2i(a, b),
		"wrong": not gueltig
	})
	swap_performed.emit(a, b, true)
	after_change()
	check_limits()

	return SwapResult.CORRECT if gueltig else SwapResult.WRONG


func lokal_richtig(a: int, b: int) -> bool:
	var eltern := mini(a, b)
	var kind := maxi(a, b)
	if kind >= state.heap_size or (kind - 1) >> 1 != eltern:
		return false
	var kind_wert := state.key_at(kind)
	if kind_wert <= state.key_at(eltern):
		return false
	var geschwister := kind + 1 if kind % 2 == 1 else kind - 1
	return geschwister >= state.heap_size or kind_wert >= state.key_at(geschwister)


func start_auto() -> void:
	if level_mode and not allow_auto_play:
		return
	if limit_locked or auto_running or is_finished():
		return
	auto_running = true
	timer.start(step_interval)
	auto_play_changed.emit(true)

func pause_auto() -> void:
	if not auto_running:
		return
	auto_running = false
	timer.stop()
	auto_play_changed.emit(false)


func toggle_auto() -> void:
	if auto_running:
		pause_auto()
	else:
		start_auto()


func set_step_interval(seconds: float) -> void:
	step_interval = maxf(seconds, 0.02)
	if auto_running:
		timer.start(step_interval)


func build_items(numbers: Array[int], sizes: Array[int], colors: Array[int]) -> void:
	pause_auto()
	initial_items.clear()
	for index in numbers.size():
		initial_items.append(HeapItem.create(numbers[index], sizes[index], colors[index]))
	load_state()


func replace_ranks(text: String, is_size: bool) -> bool:
	if level_mode:
		return false
	var parsed := parse_ints(text)
	if parsed.is_empty() or parsed.size() != initial_items.size():
		return false
	for rank in parsed:
		if rank < 1 or rank > MAX_RANK:
			return false
	pause_auto()
	for index in parsed.size():
		if is_size:
			initial_items[index].size_rank = parsed[index]
		else:
			initial_items[index].color_rank = parsed[index]
	load_state()
	return true


func random_unique(amount: int, maximum: int) -> Array[int]:
	var pool: Array[int] = []
	for number in range(1, maximum + 1):
		pool.append(number)
	pool.shuffle()
	var result: Array[int] = []
	for index in amount:
		result.append(pool[index])
	return result


func parse_ints(text: String) -> Array[int]:
	var parsed: Array[int] = []
	var trenner := RegEx.create_from_string("[.,;\\s]+")
	for part in trenner.sub(text, ",", true).split(",", false):
		var cleaned := part.strip_edges()
		if not cleaned.is_valid_int():
			parsed.clear()
			return parsed
		parsed.append(cleaned.to_int())
	return parsed


func after_change() -> void:
	if not is_finished():
		var probe := state.copy()
		if probe.advance() == HeapSortState.NO_SWAP:
			state = probe
	emit_changed()
	if is_finished():
		pause_auto()
		finished.emit()


func emit_changed() -> void:
	array_changed.emit(get_items(), get_sorted_count())
	phase_changed.emit(state.phase)
	hint_changed.emit(get_current_hint())
	limits_changed.emit(moves_used, move_limit, errors_used, error_limit)


func on_timer() -> void:
	if not step_forward():
		pause_auto()


func get_current_hint() -> String:
	match state.phase:
		HeapSortState.Phase.BUILD:
			return "Vergleiche die Elternknoten mit ihren Kindern. Der größte Wert muss oben stehen."
		HeapSortState.Phase.SORT:
			return "Tausche die Wurzel mit dem letzten unsortierten Element oder stelle die Max-Heap-Bedingung wieder her."
		HeapSortState.Phase.DONE:
			return "Alle Elemente wurden erfolgreich sortiert!"
	return ""


func calculate_required_moves() -> int:
	var test_state := HeapSortState.create(initial_items, attributes)
	var count: int = 0
	while test_state.phase != HeapSortState.Phase.DONE:
		var pair := test_state.advance()
		if pair != HeapSortState.NO_SWAP:
			count += 1
	return count


func reset_limits() -> void:
	moves_used = 0
	errors_used = 0
	limit_locked = false

	required_moves = calculate_required_moves()

	if level_mode:
		error_limit = max_errors
		move_limit = zuglimit(max_moves)
	else:
		error_limit = freies_fehlerlimit()
		move_limit = -1


func zuglimit(grundwert: int) -> int:
	if grundwert < 0:
		return -1
	if error_limit < 0:
		return grundwert
	return maxi(grundwert, required_moves + error_limit + 1)


func freies_fehlerlimit() -> int:
	if SettingsStartup.fehlerlimit_aus():
		return -1
	return maxi(0, int(SettingsStartup.get_setting("gameplay", "error_limit", 3)))


func aktualisiere_fehlerlimit() -> void:
	if level_mode:
		return
	error_limit = freies_fehlerlimit()
	move_limit = -1
	limits_changed.emit(moves_used, move_limit, errors_used, error_limit)

func check_limits() -> void:
	if not challenge_mode or limit_locked or is_finished():
		return

	if error_limit >= 0 and errors_used > error_limit:
		limit_locked = true
		pause_auto()
		limit_reached.emit("errors")

	elif move_limit >= 0 and moves_used >= move_limit:
		limit_locked = true
		pause_auto()
		limit_reached.emit("moves")

func load_fixed_level() -> void:
	var amount := clampi(node_count, 1, MAX_NODES)

	if not use_numbers and not use_sizes and not use_colors:
		push_error("Level: Kein Sortierattribut aktiviert.")
		limit_locked = true
		return

	var numbers := parse_level_field(
		custom_numbers,
		amount,
		use_numbers,
		false,
		0
	)

	var sizes := parse_level_field(
		custom_sizes,
		amount,
		use_sizes,
		true,
		1
	)

	var colors := parse_level_field(
		custom_colors,
		amount,
		use_colors,
		true,
		1
	)

	if numbers.is_empty() or sizes.is_empty() or colors.is_empty():
		push_error("Level %d: Ungueltige Startkonfiguration." % level_number)
		limit_locked = true
		return

	build_items(numbers, sizes, colors)


func parse_level_field(
	text: String,
	amount: int,
	enabled: bool,
	is_rank: bool,
	default_value: int
) -> Array[int]:

	var result: Array[int] = []

	if not enabled:
		result.resize(amount)
		result.fill(default_value)
		return result

	for part in text.split(",", true):
		var cleaned := part.strip_edges()

		if not cleaned.is_valid_int():
			return []

		var value := cleaned.to_int()

		if is_rank and (value < 1 or value > MAX_RANK):
			return []

		result.append(value)

	if result.size() != amount:
		return []

	return result
