class_name HintLabel
extends Label
## Zeigt situationsabhängige Hinweistexte zum Heapsort an.
## Hört nur auf vorhandene Signale von HeapSort und HeapTree – am Backend muss nichts geändert werden.
##
## Einbau: Label in die Szene setzen, dieses Skript anhängen,
## im Inspector "Heap Sort" und "Heap Tree" zuweisen. Texte sind im Inspector editierbar.
##
## Platzhalter in den Texten (werden durch die Werte der Kugeln ersetzt):
##   {gross} / {klein}   größere bzw. kleinere der beiden getauschten Kugeln
##   {eltern} / {kind}   Elternknoten bzw. (größeres) Kind
##   {wert}              die Kugel, über der die Maus ist
##   {spitze} / {letzte} Kugel an der Spitze bzw. letzte unsortierte Kugel
##   {dran}              die Kugel, die laut Algorithmus als Nächstes dran ist
## Ein leerer Text schaltet die jeweilige Situation ab.

@export var heap_sort: HeapSort
@export var heap_tree: HeapTree

@export_group("Verhalten")
## Hinweis beim Überfahren eines Knotens mit der Maus anzeigen.
@export var show_node_hints_on_hover: bool = true
## Sekunden, die ein Zug-Hinweis stehen bleibt. 0 = bis zum nächsten Hinweis.
@export var event_duration: float = 0.0
## Auch Züge von Vorwärts-Button / Auto-Play erklären.
@export var explain_auto_moves: bool = true

@export_group("Texte: Start und Ende")
@export_multiline var text_start: String = "Baue zuerst einen Max-Heap: Jeder Elternknoten muss größer sein als seine Kinder. Fang beim letzten Elternknoten unten an und arbeite dich nach oben bis zur Spitze."
@export_multiline var text_phase_correct: String = "Alle Knoten sind erfüllt, der Max-Heap steht! An der Spitze liegt jetzt das größte Element: die {spitze}. Tausche sie gegen das letzte unsortierte Element ganz rechts unten, das ist die {letzte}."
@export_multiline var text_sorted: String = "Du hast den Baum erfolgreich sortiert! Alle Kugeln liegen jetzt nach ihrem Wert sortiert in den Socken."

@export_group("Texte: Richtige Züge")
@export_multiline var text_sift_continue: String = "Richtig! Die {gross} ist nach oben gerückt, die {klein} ist eine Ebene nach unten gesunken. Ihr größeres Kind ist aber die {kind}, deshalb muss sie weiter nach unten."
@export_multiline var text_sift_done_build: String = "Richtig! Die {gross} ist nach oben gerückt, die {klein} hat ihren Platz gefunden. Dieser Teil des Baums ist jetzt in Ordnung. Als Nächstes ist die {dran} dran."
@export_multiline var text_extract_correct: String = "Super! Die {gross} war das größte Element und ist jetzt fertig sortiert. Die {klein} steht nun an der Spitze und ist zu klein dafür. Lass sie nach unten sinken: Tausche sie immer mit ihrem größeren Kind."
@export_multiline var text_correct_swap: String = "Das war ein guter Tausch!"
@export_multiline var text_auto_prefix: String = "Automatischer Schritt: "

@export_group("Texte: Falsche Züge")
@export_multiline var text_wrong_swap: String = "Der letzte Tausch war vielleicht nicht optimal."
@export_multiline var text_not_connected: String = "Die {gross} und die {klein} hängen nicht direkt aneinander. Tausche immer nur einen Elternknoten mit einem seiner direkten Kinder."
@export_multiline var text_unnecessary_swap: String = "Dieser Tausch war unnötig: Die {eltern} war schon größer als die {kind}. Jetzt steht oben das kleinere Element, und die Heap-Bedingung ist hier verletzt."
@export_multiline var text_smaller_child: String = "Fast! Tausche immer mit dem größeren der beiden Kinder. Hier wäre die {kind} richtig gewesen, sonst steht oben wieder ein Element, das kleiner ist als sein Geschwister."
@export_multiline var text_sinking_first: String = "Richtige Idee, aber noch nicht dran: Erst muss die {dran} fertig nach unten sinken. Tausche sie mit ihrem größeren Kind."
@export_multiline var text_wrong_order: String = "Richtige Idee, aber noch nicht dran: Der Heap wird von unten nach oben aufgebaut. Als Nächstes ist die {dran} dran."
@export_multiline var text_phase_incorrect: String = "Es gibt noch Knoten, welche nicht ganz erfüllt sind. Die Spitze darf erst ans Ende getauscht werden, wenn der ganze Max-Heap steht."
@export_multiline var text_phase_wrong_swap: String = "Der Max-Heap stand schon! Jetzt wäre dieser Tausch dran: die {spitze} an der Spitze gegen die {letzte}, das letzte unsortierte Element."
@export_multiline var text_undo_tip: String = "Tipp: Zieh dieselben zwei Kugeln nochmal aufeinander, um den Zug rückgängig zu machen."
@export_multiline var text_last_error: String = "Achtung: Noch ein Fehler und die Runde ist vorbei!"

@export_group("Texte: Rückgängig und abgelehnt")
@export_multiline var text_undo: String = "Zug zurückgenommen: Die {gross} und die {klein} stehen wieder an ihrem alten Platz."
@export_multiline var text_undo_wrong: String = "Fehler zurückgenommen: Die {gross} und die {klein} stehen wieder an ihrem alten Platz. Der Zug wird dir gutgeschrieben, der Fehler bleibt aber gezählt."
@export_multiline var text_rejected_sorted: String = "Die {wert} ist schon fertig sortiert. Sortierte Kugeln bleiben an ihrem Platz und werden nicht mehr getauscht."
@export_multiline var text_rejected_locked: String = "Diese Runde ist vorbei. Starte sie neu, um weiterzuspielen."

@export_group("Texte: Maus über Kugel")
@export_multiline var text_node_valid: String = "Dieser Knoten erfüllt die Heap-Bedingung bereits, das kann sich allerdings noch ändern, wenn du weitere Knoten erfüllst. Schau also immer, ob sich Knoten verändern und was es bedeutet."
@export_multiline var text_node_invalid: String = "In diesem Knoten ist die Heap-Bedingung nicht erfüllt: Die {kind} darunter ist größer als die {eltern}. Oben muss immer das größte Element stehen."
@export_multiline var text_node_sinking: String = "Die {wert} sinkt gerade nach unten. Ihr größeres Kind ist die {kind}, mit dieser Kugel muss sie als Nächstes tauschen."
@export_multiline var text_node_root_ready: String = "Die {wert} ist das größte Element im Heap. Tausche sie gegen die {letzte}, das letzte unsortierte Element, dann ist sie fertig sortiert."
@export_multiline var text_node_leaf: String = "Diese Kugel hat keine Kinder. Ein Blatt erfüllt die Heap-Bedingung immer."
@export_multiline var text_node_sorted: String = "Diese Kugel ist schon fertig sortiert und wird nicht mehr bewegt."
@export_group("")

var event_text: String = ""
var event_serial: int = 0
var hovered_index: int = -1
## Merkt sich pro Verlaufseintrag, ob der Zug falsch war (für den Rückgängig-Text).
var wrong_by_history: Dictionary = {}
## Zählt jeden echten Zug und jedes Rückgängig. Ändert sich der Zähler nach dem
## Loslassen einer Kugel nicht, hat HeapSort den Tausch abgelehnt.
var change_serial: int = 0
## Rückgängig bis zum Anfang leert auch die History. Das ist dann aber kein Neustart.
var just_undone: bool = false


func _ready() -> void:
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if heap_sort == null:
		push_error("HintLabel: 'Heap Sort' ist im Inspector nicht zugewiesen")
		return
	heap_sort.swap_performed.connect(on_swap_performed)
	heap_sort.swap_undone.connect(on_swap_undone)
	heap_sort.finished.connect(on_finished)
	heap_sort.array_changed.connect(on_array_changed)
	if heap_tree != null:
		heap_tree.swap_requested.connect(on_swap_requested)
	refresh()


# ---------------------------------------------------------------- Ereignisse

## Wird nach jedem ausgeführten Tausch gesendet (Spieler oder Auto-Play).
## Der Zustand VOR dem Zug steht in heap_sort.history.back()["state"].
func on_swap_performed(a: int, b: int, by_user: bool) -> void:
	change_serial += 1
	var entry: Dictionary = heap_sort.history.back()
	var wrong: bool = entry.get("wrong", false)
	wrong_by_history[heap_sort.history.size()] = wrong
	if heap_sort.is_finished():
		return # on_finished übernimmt
	var before: HeapSortState = entry["state"]
	if not by_user:
		if explain_auto_moves:
			show_event(join(text_auto_prefix, explain_correct(a, b, before)))
		elif all_nodes_valid(heap_sort.state):
			show_event(fill(text_phase_correct, heap_sort.state))
		return
	if not wrong:
		show_event(explain_correct(a, b, before))
		return
	var message := explain_wrong(a, b, before)
	# Beendet dieser Zug die Runde, zeigt das Limit-Popup alles Weitere.
	if heap_sort.challenge_mode and not round_over():
		message = join_lines(message, text_undo_tip)
		if heap_sort.error_limit > 0 and heap_sort.errors_used == heap_sort.error_limit:
			message = join_lines(message, text_last_error)
	show_event(message)


## Gleiche Prüfung wie HeapSort.check_limits(), die erst NACH diesem Signal läuft.
func round_over() -> bool:
	if heap_sort.error_limit >= 0 and heap_sort.errors_used > heap_sort.error_limit:
		return true
	return heap_sort.move_limit >= 0 and heap_sort.moves_used >= heap_sort.move_limit


## Rückgängig (Zurück-Button oder dieselben Kugeln nochmal aufeinanderziehen).
func on_swap_undone(a: int, b: int) -> void:
	change_serial += 1
	just_undone = true
	var key := heap_sort.history.size() + 1
	var was_wrong: bool = wrong_by_history.get(key, false)
	wrong_by_history.erase(key)
	var template := text_undo_wrong if was_wrong and heap_sort.challenge_mode else text_undo
	show_event(pair_text(template, a, b, heap_sort.state))


func on_finished() -> void:
	show_event(text_sorted)


## Wird bei jeder Änderung gesendet. Leere History = neue Runde / Neustart.
func on_array_changed(_items: Array[HeapItem], _sorted_count: int) -> void:
	var after_undo := just_undone
	just_undone = false
	if heap_sort.history.is_empty() and not after_undo:
		wrong_by_history.clear()
		# Startverteilung ist zufällig schon ein gültiger Heap? Dann direkt Phasen-Hinweis.
		if all_nodes_valid(heap_sort.state):
			show_event(fill(text_phase_correct, heap_sort.state))
		else:
			show_event(text_start)
	else:
		refresh()


## Spieler hat eine Kugel auf eine andere gezogen. Kommt VOR manual_swap an,
## deshalb wird das Ergebnis erst am Ende des Frames geprüft.
func on_swap_requested(a: int, b: int) -> void:
	check_rejected.call_deferred(a, b, change_serial)


func check_rejected(a: int, b: int, serial_before: int) -> void:
	if change_serial != serial_before:
		return # Tausch oder Rückgängig hat stattgefunden
	if heap_sort.is_finished():
		return
	if heap_sort.limit_locked:
		show_event(text_rejected_locked)
		return
	var state := heap_sort.state
	var sorted_index := a if a >= state.heap_size else b
	if sorted_index >= state.heap_size and sorted_index < state.items.size():
		show_event(text_rejected_sorted.format({"wert": value(state, sorted_index)}))


# ---------------------------------------------------------------- Erklärungen

## Richtiger Zug: was genau ist passiert und wie geht es weiter?
func explain_correct(a: int, b: int, before: HeapSortState) -> String:
	var after := heap_sort.state
	if a == b or a < 0 or b < 0:
		return ""
	if all_nodes_valid(before) and is_extract_pair(a, b, before):
		var last := before.heap_size - 1
		var values := {"gross": value(before, 0), "klein": value(before, last)}
		return fill(text_extract_correct, after, values)
	var parent := mini(a, b)
	var child := maxi(a, b)
	var values := {
		"gross": value(before, child),
		"klein": value(before, parent),
	}
	if after.current >= 0 and after.current < after.heap_size:
		var target := after.sift_target(after.current)
		if target != after.current:
			values["kind"] = value(after, target)
			return fill(text_sift_continue, after, values)
	if all_nodes_valid(after):
		return fill(text_phase_correct, after)
	var next_pair := after.copy().advance()
	if next_pair != HeapSortState.NO_SWAP:
		values["dran"] = value(after, mini(next_pair.x, next_pair.y))
		return fill(text_sift_done_build, after, values)
	return text_correct_swap


## Falscher Zug: welcher Fehler genau?
func explain_wrong(a: int, b: int, before: HeapSortState) -> String:
	var preferred := Vector2i(a, b) if heap_sort.level_mode else HeapSortState.NO_SWAP
	var expected := before.copy().advance(preferred)
	if all_nodes_valid(before):
		# Heap war fertig, erwartet war Wurzel <-> letztes Element
		return pick(fill(text_phase_wrong_swap, before), text_wrong_swap)
	if is_extract_pair(a, b, before):
		# Spieler wollte schon Wurzel <-> letztes tauschen, Heap war aber noch nicht fertig
		return pick(text_phase_incorrect, text_wrong_swap)
	var parent := mini(a, b)
	var child := maxi(a, b)
	var values := {
		"gross": value(before, maxi_key(before, a, b)),
		"klein": value(before, mini_key(before, a, b)),
		"eltern": value(before, parent),
		"kind": value(before, child),
	}
	if (child - 1) >> 1 != parent:
		return pick(text_not_connected.format(values), text_wrong_swap)
	if before.key_at(parent) >= before.key_at(child):
		return pick(text_unnecessary_swap.format(values), text_wrong_swap)
	var target := before.sift_target(parent)
	if target != child:
		values["kind"] = value(before, target)
		return pick(text_smaller_child.format(values), text_wrong_swap)
	# Richtige Art von Tausch, aber ein anderer Knoten ist gerade dran
	if expected != HeapSortState.NO_SWAP:
		values["dran"] = value(before, mini(expected.x, expected.y))
		if before.current >= 0 and before.sift_target(before.current) != before.current:
			return pick(text_sinking_first.format(values), text_wrong_swap)
		return pick(text_wrong_order.format(values), text_wrong_swap)
	return text_wrong_swap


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
	if index >= state.items.size():
		return ""
	if index >= state.heap_size:
		return text_node_sorted
	var values := {"wert": value(state, index)}
	if index == 0 and all_nodes_valid(state):
		return fill(text_node_root_ready, state, values)
	var has_children := index * 2 + 1 < state.heap_size
	if not has_children:
		return text_node_leaf
	var target := state.sift_target(index)
	values["eltern"] = values["wert"]
	values["kind"] = value(state, target)
	if index == state.current and target != index:
		return pick(text_node_sinking.format(values), text_node_invalid.format(values))
	return text_node_valid if target == index else text_node_invalid.format(values)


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


# ---------------------------------------------------------------- Text-Helfer

## Wert einer Kugel, so wie er verglichen wird.
## Kugel so benennen, wie man sie im Spiel sieht (für "die ..."-Sätze, Nominativ/Akkusativ):
## nur Zahl: "58" · nur Farbe: "blaue Kugel (Wert 12)" · Zahl + Farbe: "blaue 3 (Wert 15)"
## Größe + Farbe: "große rote Kugel (Wert 16)" · alles: "große blaue 3 (Wert 30)"
static func value(state: HeapSortState, index: int) -> String:
	if index < 0 or index >= state.items.size():
		return "?"
	var item := state.items[index]
	var attr := state.attributes
	var mit_zahl := HeapItem.has_attribute(attr, HeapItem.Attribute.NUMBER)
	var mit_groesse := HeapItem.has_attribute(attr, HeapItem.Attribute.SIZE)
	var mit_farbe := HeapItem.has_attribute(attr, HeapItem.Attribute.COLOR)
	if mit_zahl and not mit_groesse and not mit_farbe:
		return str(item.number)
	var teile: Array[String] = []
	if mit_groesse:
		teile.append(groessen_wort(item.size_rank))
	if mit_farbe:
		teile.append(farb_wort(item.color_rank))
	teile.append(str(item.number) if mit_zahl else "Kugel")
	return " ".join(teile) + " (Wert %d)" % state.key_at(index)


## Adjektiv zur Farbe (gleiche Farbskala wie die Kugeln, HeapItem.default_palette()).
static func farb_wort(rang: int) -> String:
	var farbton := (rang - 1) / 15.0 * 0.85 * 360.0
	if farbton < 20.0: return "rote"
	if farbton < 45.0: return "orange"
	if farbton < 75.0: return "gelbe"
	if farbton < 160.0: return "grüne"
	if farbton < 200.0: return "türkise"
	if farbton < 260.0: return "blaue"
	if farbton < 320.0: return "lila"
	return "pinke"


static func groessen_wort(rang: int) -> String:
	if rang <= 5: return "kleine"
	if rang <= 10: return "mittlere"
	return "große"


## Setzt {spitze} und {letzte} plus weitere Werte in einen Text ein.
static func fill(template: String, state: HeapSortState, values: Dictionary = {}) -> String:
	var all := values.duplicate()
	if state.heap_size > 0:
		all["spitze"] = value(state, 0)
		all["letzte"] = value(state, state.heap_size - 1)
	return template.format(all)


## {gross}/{klein} für ein getauschtes Paar (nach dem Rücktausch).
static func pair_text(template: String, a: int, b: int, state: HeapSortState) -> String:
	return template.format({
		"gross": value(state, maxi_key(state, a, b)),
		"klein": value(state, mini_key(state, a, b)),
	})


static func maxi_key(state: HeapSortState, a: int, b: int) -> int:
	return a if state.key_at(a) >= state.key_at(b) else b


static func mini_key(state: HeapSortState, a: int, b: int) -> int:
	return b if state.key_at(a) >= state.key_at(b) else a


## Erster Text, oder der Ersatz, falls er im Inspector geleert wurde.
static func pick(preferred: String, fallback: String) -> String:
	return preferred if not preferred.strip_edges().is_empty() else fallback


static func join(prefix: String, message: String) -> String:
	return "" if message.is_empty() else prefix + message


static func join_lines(first: String, second: String) -> String:
	if second.strip_edges().is_empty():
		return first
	if first.strip_edges().is_empty():
		return second
	return first + "\n" + second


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
