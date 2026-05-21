class_name Inventory extends HBoxContainer

@export var items: Array[ItemSlot] = []
@export var item: int = -1

signal OnSwapped(a_index: int, a_slot: ItemSlot)

func SwapSelect(a_index: int) -> void:
	item = -1 if a_index == item else a_index
	OnSwapped.emit(item, items[item] if item != -1 else null)
