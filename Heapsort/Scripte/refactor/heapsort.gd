class_name HeapSort
extends Node

signal arrayChanged(values: Array[int], sortedCount: int)
signal swapPerformed(a: int, b: int, byUser: bool)
signal swapUndone(a: int, b: int)
signal autoPlayChanged(running: bool)
signal finished
signal phaseChanged(phase: int)
signal hintChanged(hint: String)
signal limitsChanged(moves: int, maxMoves: int, errors: int, maxErrors: int)
signal limitReached(reason: String)

enum SwapResult { REJECTED, WRONG, CORRECT }

const MAXNODES := 15

@export var stepInterval: float = 0.8
@export var challengeMode: bool = true

var initialValues: Array[int] = []
var state: HeapSortState
var history: Array[Dictionary] = []
var timer: Timer
var autoRunning: bool = false

var movesUsed: int = 0
var errorsUsed: int = 0

var requiredMoves: int = 0
var moveLimit: int = 0
var errorLimit: int = 0

var limitLocked: bool = false


func _ready() -> void:
	challengeMode = true

	state = HeapSortState.create(initialValues)

	timer = Timer.new()
	timer.one_shot = false
	timer.timeout.connect(onTimer)
	add_child(timer)

	resetLimits()


func setValues(newValues: Array[int]) -> bool:
	if newValues.is_empty() or newValues.size() > MAXNODES:
		return false

	pauseAuto()
	initialValues.assign(newValues)
	loadState()
	return true


func setNodeCount(count: int) -> void:
	var size := clampi(count, 1, MAXNODES)
	var pool: Array[int] = []

	for number in range(1, 100):
		pool.append(number)

	pool.shuffle()

	var generated: Array[int] = []

	for index in size:
		generated.append(pool[index])

	setValues(generated)


func setCustomNumbers(text: String) -> bool:
	var parsed: Array[int] = []

	for part in text.split(",", false):
		var cleaned := part.strip_edges()

		if not cleaned.is_valid_int():
			return false

		parsed.append(cleaned.to_int())

	return setValues(parsed)


func reset() -> void:
	pauseAuto()
	loadState()


func loadState() -> void:
	history.clear()
	state = HeapSortState.create(initialValues)
	resetLimits()
	emitChanged()


func getArray() -> Array[int]:
	var copied: Array[int] = []
	copied.assign(state.values)
	return copied


func getSortedCount() -> int:
	return state.getSortedCount()


func getHeapSize() -> int:
	return state.heapSize


func getCurrentIndex() -> int:
	return state.current


func isSorted(index: int) -> bool:
	return index >= state.heapSize


func isFinished() -> bool:
	return state.phase == HeapSortState.Phase.DONE


func canUndo() -> bool:
	return not limitLocked and not history.is_empty()


func isAutoRunning() -> bool:
	return autoRunning


func getNextSwap() -> Vector2i:
	return state.copy().advance()


func stepForward() -> bool:
	if limitLocked or isFinished():
		return false

	var before := state.copy()
	var pair := state.advance()

	history.append({
		"state": before,
		"pair": pair,
		"wrong": false
	})

	if pair != HeapSortState.NOSWAP:
		if challengeMode:
			movesUsed += 1

		swapPerformed.emit(pair.x, pair.y, false)

	afterChange()
	checkLimits()
	return true


func stepBackward() -> bool:
	if limitLocked or history.is_empty():
		return false

	pauseAuto()

	var entry: Dictionary = history.pop_back()
	state = entry["state"]

	var pair: Vector2i = entry["pair"]

	if pair != HeapSortState.NOSWAP:
		if challengeMode:
			movesUsed = maxi(0, movesUsed - 1)

		swapUndone.emit(pair.x, pair.y)

	emitChanged()
	return true


func manualSwap(a: int, b: int) -> SwapResult:
	if limitLocked or isFinished():
		return SwapResult.REJECTED

	if a == b or a < 0 or b < 0:
		return SwapResult.REJECTED

	if a >= state.values.size() or b >= state.values.size():
		return SwapResult.REJECTED

	var expected := getNextSwap()

	var matches := (
		(expected.x == a and expected.y == b)
		or
		(expected.x == b and expected.y == a)
	)

	# Manuelles Rueckgaengigmachen erkennen.
	if not history.is_empty():
		var lastEntry: Dictionary = history.back()
		var lastPair: Vector2i = lastEntry["pair"]

		var samePair := (
			(lastPair.x == a and lastPair.y == b)
			or
			(lastPair.x == b and lastPair.y == a)
		)

		var lastWasWrong: bool = lastEntry.get("wrong", false)

		if samePair and (lastWasWrong or not matches):
			if stepBackward():
				return SwapResult.CORRECT

	# Bereits sortierte Elemente nicht erneut tauschen.
	if a >= state.heapSize or b >= state.heapSize:
		return SwapResult.REJECTED

	pauseAuto()

	var before := state.copy()

	if matches:
		state.advance()
	else:
		state.swapValues(a, b)
		state.restartHeapify()

	# Zuege und Fehler zaehlen.
	if challengeMode:
		movesUsed += 1

		if not matches:
			errorsUsed += 1

	# Zustand vor dem Tausch speichern.
	history.append({
		"state": before,
		"pair": Vector2i(a, b),
		"wrong": not matches
	})

	swapPerformed.emit(a, b, true)

	afterChange()
	checkLimits()

	return SwapResult.CORRECT if matches else SwapResult.WRONG


func startAuto() -> void:
	if limitLocked or autoRunning or isFinished():
		return

	autoRunning = true
	timer.start(stepInterval)
	autoPlayChanged.emit(true)


func pauseAuto() -> void:
	if not autoRunning:
		return

	autoRunning = false
	timer.stop()
	autoPlayChanged.emit(false)


func toggleAuto() -> void:
	if autoRunning:
		pauseAuto()
	else:
		startAuto()


func setStepInterval(seconds: float) -> void:
	stepInterval = maxf(seconds, 0.02)

	if autoRunning:
		timer.start(stepInterval)


func afterChange() -> void:
	emitChanged()

	if isFinished():
		pauseAuto()
		finished.emit()


func emitChanged() -> void:
	arrayChanged.emit(getArray(), getSortedCount())
	phaseChanged.emit(state.phase)
	hintChanged.emit(getCurrentHint())

	limitsChanged.emit(
		movesUsed,
		moveLimit,
		errorsUsed,
		errorLimit
	)


func onTimer() -> void:
	if not stepForward():
		pauseAuto()


func getCurrentHint() -> String:
	match state.phase:
		HeapSortState.Phase.BUILD:
			return "Vergleiche die Elternknoten mit ihren Kindern. Der größte Wert muss oben stehen."

		HeapSortState.Phase.SORT:
			return "Tausche die Wurzel mit dem letzten unsortierten Element oder stelle die Max-Heap-Bedingung wieder her."

		HeapSortState.Phase.DONE:
			return "Alle Elemente wurden erfolgreich sortiert!"

	return ""


func calculateRequiredMoves() -> int:
	var testState := HeapSortState.create(initialValues)
	var count: int = 0

	while testState.phase != HeapSortState.Phase.DONE:
		var pair := testState.advance()

		if pair != HeapSortState.NOSWAP:
			count += 1

	return count


func resetLimits() -> void:
	movesUsed = 0
	errorsUsed = 0
	limitLocked = false

	requiredMoves = calculateRequiredMoves()
	moveLimit = requiredMoves

	errorLimit = maxi(0, int(
		SettingsStartup.get_setting("gameplay", "error_limit", 3)
	))


func checkLimits() -> void:
	if not challengeMode or limitLocked or isFinished():
		return

	if errorsUsed > errorLimit:
		limitLocked = true
		pauseAuto()
		limitReached.emit("errors")

	elif movesUsed >= moveLimit:
		limitLocked = true
		pauseAuto()
		limitReached.emit("moves")
