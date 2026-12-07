class_name HeapItem
extends RefCounted

enum Attribute { NUMBER = 1, SIZE = 2, COLOR = 4 }

var number: int = 0
var size_rank: int = 1
var color_rank: int = 1


static func create(new_number: int, new_size_rank: int, new_color_rank: int) -> HeapItem:
	var item := HeapItem.new()
	item.number = new_number
	item.size_rank = new_size_rank
	item.color_rank = new_color_rank
	return item


static func default_palette() -> Array[Color]:
	var palette: Array[Color] = []
	for index in 15:
		palette.append(Color.from_hsv(index / 15.0 * 0.85, 0.75, 0.95))
	return palette


static func has_attribute(attributes: int, attribute: int) -> bool:
	return (attributes & attribute) != 0


func key(attributes: int) -> int:
	var total := 0
	if has_attribute(attributes, Attribute.NUMBER):
		total += number
	if has_attribute(attributes, Attribute.SIZE):
		total += size_rank
	if has_attribute(attributes, Attribute.COLOR):
		total += color_rank
	return total


func display_text(attributes: int, show_total: bool) -> String:
	if show_total:
		return str(key(attributes))
	if has_attribute(attributes, Attribute.NUMBER):
		return str(number)
	return ""
