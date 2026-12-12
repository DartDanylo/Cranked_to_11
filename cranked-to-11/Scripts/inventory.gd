class_name Inventory
extends Resource

signal inventory_updated

@export var slots: Array[InventorySlot] = []



func add_item(item: ItemData, amount: int = 1) -> bool:
	
	for slot in slots:
		if amount <= 0:
			break
		if slot != null and slot.item == item and slot.quantity > 0 and slot.quantity < item.max_stack:
			var add := mini(amount, item.max_stack - slot.quantity)
			slot.quantity += add
			amount -= add

	
	for slot in slots:
		if amount <= 0:
			break
		if slot != null and (slot.item == null or slot.quantity == 0):
			slot.item = item
			slot.quantity = mini(amount, item.max_stack)
			amount -= slot.quantity

	inventory_updated.emit()
	return amount <= 0
