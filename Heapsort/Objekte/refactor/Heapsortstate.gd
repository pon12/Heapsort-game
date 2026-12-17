class_name HeapSortState
extends RefCounted

enum Phase { BUILD, SORT, DONE }

const NO_SWAP := Vector2i(-1, -1)

var items: Array[HeapItem] = []
var attributes: int = HeapItem.Attribute.NUMBER
var phase: Phase = Phase.BUILD
var build_index: int = -1
var current: int = -1
var heap_size: int = 0


static func create(source: Array[HeapItem], active_attributes: int) -> HeapSortState:
	var state := HeapSortState.new()
	state.items.assign(source)
	state.attributes = active_attributes
	state.heap_size = source.size()
	state.restart_heapify()
	return state


func copy() -> HeapSortState:
	var state := HeapSortState.new()
	state.items.assign(items)
	state.attributes = attributes
	state.phase = phase
	state.build_index = build_index
	state.current = current
	state.heap_size = heap_size
	return state


func restart_heapify() -> void:
	current = -1
	if heap_size <= 1:
		heap_size = 0
		phase = Phase.DONE
		return
	phase = Phase.BUILD
	build_index = (heap_size >> 1) - 1


func get_sorted_count() -> int:
	return items.size() - heap_size


func key_at(index: int) -> int:
	return items[index].key(attributes)


func swap_items(a: int, b: int) -> void:
	var temp := items[a]
	items[a] = items[b]
	items[b] = temp


func sift_target(index: int, preferred: Vector2i = NO_SWAP) -> int:
	var largest := index
	var left := index * 2 + 1
	var right := left + 1
	if left < heap_size and key_at(left) > key_at(largest):
		largest = left
	if right < heap_size:
		if key_at(right) > key_at(largest):
			largest = right
		elif largest == left and key_at(right) == key_at(left):
			var prefers_right := (
				(preferred.x == index and preferred.y == right)
				or
				(preferred.x == right and preferred.y == index)
			)
			if prefers_right:
				largest = right
	return largest


func alle_gleich() -> bool:
	for index in range(1, heap_size):
		if key_at(index) != key_at(0):
			return false
	return true


func advance(preferred: Vector2i = NO_SWAP) -> Vector2i:
	while phase != Phase.DONE:
		if current >= 0:
			var target := sift_target(current, preferred)
			if target == current:
				current = -1
				if phase == Phase.BUILD:
					build_index -= 1
				continue
			var sift_pair := Vector2i(current, target)
			swap_items(current, target)
			current = target
			return sift_pair
		if phase == Phase.BUILD:
			if build_index < 0:
				phase = Phase.SORT
			else:
				current = build_index
			continue
		if alle_gleich():
			heap_size = 0
			phase = Phase.DONE
			continue
		var last := heap_size - 1
		var extract_pair := Vector2i(0, last)
		swap_items(0, last)
		heap_size = last
		if heap_size <= 1:
			heap_size = 0
			phase = Phase.DONE
		else:
			current = 0
		return extract_pair
	return NO_SWAP
