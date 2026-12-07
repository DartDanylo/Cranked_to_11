class_name Inventory
extends Resource

signal inventory_updated

@export var slots: Array[InventorySlot] = []

func add_item(item: ItemData, amount: int = 1) -> bool:
	if item.max_stack > 1:
		for slot in slots:
			if slot.item == item and slot.quantity < item.max_stack:
				var space_left = item.max_stack - slot.quantity
				var amount_to_add = min(amount,space_left)
				slot.quantity+=amount_to_add
				if amount <= 0:
					inventory_updated.emit()
					return true
	for slot in slots:
		if slot.item == null:
			slot.item = item
			slot.quantity = amount
			inventory_updated.emit()
			return true
	return false
