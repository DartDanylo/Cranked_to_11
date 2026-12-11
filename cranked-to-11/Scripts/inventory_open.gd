extends Control

signal selection_changed(slot_index: int, slot: InventorySlot)
signal item_consumed(item: ItemData)
const CELL_SIZE := Vector2(100, 100)
const ICON_MARGIN := 6

@export var inventory: Inventory
@export var grid: GridContainer


var selected_index := -1

var _cells: Array[Panel] = []        
var _cell_slot: Array[int] = []      
var _style_normal: StyleBoxFlat
var _style_selected: StyleBoxFlat
var _name_label: Label


func _ready() -> void:
	_style_normal = _make_style(Color(0.1, 0.1, 0.12, 0.85), Color(0.35, 0.35, 0.4), 2)
	_style_selected = _make_style(Color(0.18, 0.16, 0.1, 0.95), Color(1.0, 0.85, 0.3), 3)

	_name_label = Label.new()
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_name_label.position.y -= 250
	_name_label.position.x -=50
	grid.position.y += 50
	grid.position.x+=50
	add_child(_name_label)

	if inventory:
		inventory.inventory_updated.connect(update_ui)
		update_ui()
	visibility_changed.connect(_on_visibility_changed)


func get_selected_slot() -> InventorySlot:
	if selected_index < 0 or selected_index >= inventory.slots.size():
		return null
	return inventory.slots[selected_index]


func update_ui() -> void:
	for cell in grid.get_children():
		cell.queue_free()
	_cells.clear()
	_cell_slot.clear()

	for i in inventory.slots.size():
		var slot := inventory.slots[i]
		if slot == null:
			continue
		var cell := _make_cell(slot)
		cell.gui_input.connect(_on_cell_gui_input.bind(_cells.size()))
		grid.add_child(cell)
		_cells.append(cell)
		_cell_slot.append(i)

	if _cells.is_empty():
		selected_index = -1
	elif selected_index not in _cell_slot:
		selected_index = _cell_slot[0]
	_refresh_selection()


func _make_cell(slot: InventorySlot) -> Panel:
	var cell := Panel.new()
	cell.custom_minimum_size = CELL_SIZE
	cell.mouse_filter = Control.MOUSE_FILTER_STOP

	var has_item := slot.item != null and slot.quantity > 0
	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, ICON_MARGIN)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = slot.item.icon if has_item else null
	cell.add_child(icon)

	if has_item and slot.quantity > 1:
		var qty := Label.new()
		qty.text = str(slot.quantity)
		qty.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 4)
		qty.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		qty.grow_vertical = Control.GROW_DIRECTION_BEGIN
		qty.add_theme_constant_override("outline_size", 4)
		qty.add_theme_color_override("font_outline_color", Color.BLACK)
		qty.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(qty)
	return cell


func _make_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(4)
	return style


func _refresh_selection() -> void:
	var cell_index := _cell_slot.find(selected_index)
	for i in _cells.size():
		_cells[i].add_theme_stylebox_override("panel", _style_selected if i == cell_index else _style_normal)

	var slot := get_selected_slot()
	if slot == null:
		_name_label.text = ""
	elif slot.item == null or slot.quantity <= 0:
		_name_label.text = "Empty"
	else:
		var item_name := slot.item.name if slot.item.name != "" else "Unnamed item"
		_name_label.text = "%s x%d" % [item_name, slot.quantity] if slot.quantity > 1 else item_name


func _select_cell(cell_index: int) -> void:
	if _cells.is_empty():
		return
	cell_index = clampi(cell_index, 0, _cells.size() - 1)
	var new_index := _cell_slot[cell_index]
	if new_index == selected_index:
		return
	selected_index = new_index
	_refresh_selection()
	selection_changed.emit(selected_index, get_selected_slot())


func _move_selection(step: int) -> void:
	var current := maxi(_cell_slot.find(selected_index), 0)
	var target := current + step
	# Left/right wrap around the whole grid; up/down stop at the edges.
	if absi(step) == 1:
		target = wrapi(target, 0, _cells.size())
	elif target < 0 or target >= _cells.size():
		return
	_select_cell(target)


func _input(event: InputEvent) -> void:
	if not visible or _cells.is_empty():
		return
	var cols := maxi(grid.columns, 1)
	var step := 0
	if event.is_action_pressed("move_left", true):
		step = -1
	elif event.is_action_pressed("move_right", true):
		step = 1
	elif event.is_action_pressed("move_forward", true):
		step = -cols
	elif event.is_action_pressed("move_down", true):
		step = cols
	elif event.is_action_pressed("consume", true):
		get_selected_slot().quantity-=1
		item_consumed.emit(get_selected_slot().item)
		_refresh_selection()
		update_ui()
	if step != 0:
		_move_selection(step)
		get_viewport().set_input_as_handled()


func _on_cell_gui_input(event: InputEvent, cell_index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select_cell(cell_index)
		accept_event()


func _on_visibility_changed() -> void:
	if visible:
		_refresh_selection()
