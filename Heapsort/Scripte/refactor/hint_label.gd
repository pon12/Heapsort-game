class_name HintLabel
extends Label
## Zeigt situationsabhängige Hinweistexte zum Heapsort an.
## Hört nur auf vorhandene Signale von HeapSort – am Backend muss nichts geändert werden.
##
## Einbau: Label in die Szene setzen, dieses Skript anhängen,
## im Inspector "Heap Sort" und "Heap Tree" zuweisen. Texte sind im Inspector editierbar.

@export var heap_sort: HeapSort
@export var heap_tree: HeapTree

@export_group("Verhalten")
## Hinweis beim Überfahren eines Knotens mit der Maus anzeigen.
@export var show_node_hints_on_hover: bool = true
## Sekunden, die ein Zug-Hinweis stehen bleibt. 0 = bis zum nächsten Hinweis.
@export var event_duration: float = 0.0

@export_group("Texte")
@export_multiline var text_correct_swap: String = "Das war ein guter Tausch!"
@export_multiline var text_node_valid: String = "Dieser Knoten erfüllt die Heap-Bedingung bereits, das kann sich allerdings noch ändern, wenn du weitere Knoten erfüllst. Schau also immer, ob sich Knoten verändern und was es bedeutet."
@export_multiline var text_phase_correct: String = "Alle Knoten sind erfüllt! Tausche nun das größte Element an der Spitze mit dem kleinsten Element am Boden, um die Phase abzuschließen."
@export_multiline var text_sorted: String = "Du hast den Baum erfolgreich sortiert!"
@export_multiline var text_wrong_swap: String = "Der letzte Tausch war vielleicht nicht optimal."
@export_multiline var text_node_invalid: String = "In diesem Knoten ist die Heap-Bedingung nicht erfüllt. Das heißt, dass das obere Element nicht größer ist als die unteren. Versuche die Elemente so zu tauschen, dass das größte Element immer an der Spitze steht."
@export_multiline var text_phase_incorrect: String = "Es gibt noch Knoten, welche nicht ganz erfüllt sind."
@export_multiline var text_phase_wrong_swap: String = "Tausche das oberste, größte Element mit dem kleinsten unteren Element, um die Phase abzuschließen."
@export_group("")

var event_text: String = ""
var event_serial: int = 0
var hovered_index: int = -1


func _ready() -> void:
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if heap_sort == null:
		push_error("HintLabel: 'Heap Sort' ist im Inspector nicht zugewiesen")
		return
	heap_sort.swap_performed.connect(on_swap_performed)
	heap_sort.swap_undone.connect(on_swap_undone)
	heap_sort.finished.connect(on_finished)
	heap_sort.array_changed.connect(on_array_changed)
	refresh()


# ---------------------------------------------------------------- Ereignisse

## Wird nach jedem ausgeführten Tausch gesendet (Spieler oder Auto-Play).
## Der Zustand VOR dem Zug steht in heap_sort.history.back()["state"].
func on_swap_performed(a: int, b: int, by_user: bool) -> void:
	if heap_sort.is_finished():
		return # on_finished übernimmt
	if not by_user:
		# Auto-Play / Vorwärts: nur melden, wenn der Heap gerade fertig aufgebaut ist
		if all_nodes_valid(heap_sort.state):
			show_event(text_phase_correct)
		return
	var entry: Dictionary = heap_sort.history.back()
	var before: HeapSortState = entry["state"]
	var wrong: bool = entry.get("wrong", false)

	if not wrong:
		# Korrekter Tausch – ist danach der ganze Heap erfüllt? Dann Phasen-Hinweis.
		if all_nodes_valid(heap_sort.state):
			show_event(text_phase_correct)
		else:
			show_event(text_correct_swap)
		return

	# Falscher Tausch – genauer unterscheiden:
	if all_nodes_valid(before):
		# Heap war fertig, erwartet war Wurzel <-> letztes Element
		show_event(text_phase_wrong_swap)
	elif is_extract_pair(a, b, before):
		# Spieler wollte schon Wurzel <-> letztes tauschen, Heap war aber noch nicht fertig
		show_event(text_phase_incorrect)
	else:
		show_event(text_wrong_swap)


## Rückgängig (Zurück-Button oder dieselben Kugeln nochmal aufeinanderziehen).
func on_swap_undone(_a: int, _b: int) -> void:
	show_event("")


func on_finished() -> void:
	show_event(text_sorted)


## Wird bei jeder Änderung gesendet. Leere History = neue Runde / Neustart.
func on_array_changed(_items: Array[HeapItem], _sorted_count: int) -> void:
	if heap_sort.history.is_empty():
		# Startverteilung ist zufällig schon ein gültiger Heap? Dann direkt Phasen-Hinweis.
		show_event(text_phase_correct if all_nodes_valid(heap_sort.state) else "")
	else:
		refresh()


# ---------------------------------------------------------------- Hover

func _process(_delta: float) -> void:
	if not show_node_hints_on_hover or heap_tree == null or heap_sort == null:
		return
	var index := -1
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): # nicht beim Ziehen
		index = heap_tree.node_at(heap_tree.get_global_mouse_position(), -1)
	if index != hovered_index:
		hovered_index = index
		refresh()


func hover_text(index: int) -> String:
	if index < 0 or heap_sort.is_finished():
		return ""
	var state := heap_sort.state
	# Sortierte Knoten und Blätter (keine Kinder im Heap) bekommen keinen Hinweis
	if index >= state.heap_size or index * 2 + 1 >= state.heap_size:
		return ""
	return text_node_valid if is_node_valid(state, index) else text_node_invalid


# ---------------------------------------------------------------- Anzeige

func show_event(new_text: String) -> void:
	event_text = new_text
	event_serial += 1
	refresh()
	if event_duration > 0.0 and not new_text.is_empty():
		var serial := event_serial
		await get_tree().create_timer(event_duration).timeout
		if serial == event_serial:
			event_text = ""
			refresh()


## Hover-Hinweis hat Vorrang; verlässt die Maus den Knoten, kommt der Zug-Hinweis zurück.
func refresh() -> void:
	var hover := hover_text(hovered_index) if heap_sort != null else ""
	text = hover if not hover.is_empty() else event_text
	visible = not text.is_empty()


# ---------------------------------------------------------------- Heap-Prüfungen

## Elternknoten ist mindestens so groß wie seine Kinder (innerhalb des unsortierten Bereichs).
static func is_node_valid(state: HeapSortState, index: int) -> bool:
	var left := index * 2 + 1
	var right := left + 1
	if left < state.heap_size and state.key_at(left) > state.key_at(index):
		return false
	if right < state.heap_size and state.key_at(right) > state.key_at(index):
		return false
	return true


## Alle Knoten erfüllt = als Nächstes ist "Wurzel <-> letztes Element" dran.
## Bei heap_size <= 1 gibt es nichts mehr zu tun -> false.
static func all_nodes_valid(state: HeapSortState) -> bool:
	if state.heap_size <= 1:
		return false
	for index in range(state.heap_size >> 1):
		if not is_node_valid(state, index):
			return false
	return true


static func is_extract_pair(a: int, b: int, state: HeapSortState) -> bool:
	var last := state.heap_size - 1
	return (a == 0 and b == last) or (a == last and b == 0)
