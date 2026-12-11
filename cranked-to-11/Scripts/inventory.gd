extends Control

@export var inventory: Inventory
@export var grid: GridContainer

func _ready() -> void:
	if inventory:
		inventory.inventory_updated.connect(update_ui)
		update_ui()

func update_ui() -> void:
	for cell in grid.get_children():  
		cell.queue_free()              

		
	for slot in inventory.slots:
		if slot == null:
			continue
		var cell := VBoxContainer.new()
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(64, 64)
		icon.texture = slot.item.icon if slot.item and slot.quantity > 0 else null
		cell.add_child(icon)
				
		if slot.item and slot.quantity > 1:
			var qty := Label.new()
			qty.text = str(slot.quantity)
			cell.add_child(qty)
		grid.add_child(cell)
