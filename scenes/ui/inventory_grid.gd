@tool # This allows the script to run in the editor
extends GridContainer

@export var slot_scene: PackedScene
@export var starting_slots: int = 6:
	set(value):
		starting_slots = value
		update_inventory_display()

@export var columns_count: int = 6:
	set(value):
		columns_count = value
		columns = columns_count # Sync the actual GridContainer columns
		update_inventory_display()

@export var debug_cur_items_held: int = 8:
	set(value):
		debug_cur_items_held = value
		update_inventory_display()

func _ready():
	columns = columns_count
	update_inventory_display()

func update_container_size(needed_slots: int):
	if not is_inside_tree(): return
	
	# 1. Get references to the layout values
	# We access the parent MarginContainer for its margins
	var margin_container = get_parent() as MarginContainer
	if not margin_container: return
	
	# Get MarginContainer margins
	var m_left = margin_container.get_theme_constant("margin_left")
	var m_right = margin_container.get_theme_constant("margin_right")
	var m_top = margin_container.get_theme_constant("margin_top")
	var m_bottom = margin_container.get_theme_constant("margin_bottom")
	
	# Get GridContainer separations
	var h_sep = get_theme_constant("h_separation")
	var v_sep = get_theme_constant("v_separation")
	
	# 2. Determine slot size (Assuming 32x32 based on your setup)
	# We can get this dynamically from the first child if it exists
	var slot_size = Vector2(32, 32)
	if get_child_count() > 0:
		slot_size = get_child(0).get_combined_minimum_size()
	
	# 3. Calculate rows and columns
	var rows = ceil(needed_slots / float(columns_count))
	
	# 4. Calculate total dimensions
	var total_w = (slot_size.x * columns_count) + (h_sep * (columns_count - 1)) + m_left + m_right
	var total_h = (slot_size.y * rows) + (v_sep * (rows - 1)) + m_top + m_bottom
	
	# 5. Update the PanelContainer (the grandparent)
	# Root PanelContainer -> ScrollContainer -> MarginContainer -> GridContainer
	var root_panel = margin_container.get_parent().get_parent() as PanelContainer
	if root_panel:
		# We set the custom_minimum_size so the container snaps to this size
		root_panel.custom_minimum_size = Vector2(total_w, total_h)

# This helper function handles the test data and the refresh
func update_inventory_display():
	# In tool mode, we need to ensure the scene is actually ready
	if not is_inside_tree(): 
		return
		
	var test_items = []
	for i in range(debug_cur_items_held):
		test_items.append({"name": "Item " + str(i)})
	
	refresh_inventory(test_items)

func refresh_inventory(items_array: Array):
	if slot_scene == null:
		return

	var item_count = items_array.size()
	# Math for Elden Ring style growth
	var needed_slots = max(starting_slots, ceil(item_count / float(columns_count)) * columns_count)
	print("%s current items held - %s columns per row - should be %s total inventory slots shown." % \
		[debug_cur_items_held, columns_count, int(needed_slots)])
	# 1. Clear extra slots or add new ones to match 'needed_slots'
	var current_slots = get_children()
	
	# If we have too many, remove them
	if current_slots.size() > needed_slots:
		for i in range(current_slots.size() - 1, needed_slots - 1, -1):
			var child = current_slots[i]
			remove_child(child)
			child.queue_free()
	
	# If we have too few, add them
	elif current_slots.size() < needed_slots:
		for i in range(needed_slots - current_slots.size()):
			var new_slot = slot_scene.instantiate()
			add_child(new_slot)
			# Ensure the editor 'owns' the new nodes so they show up in the tree
			if Engine.is_editor_hint():
				new_slot.owner = get_tree().edited_scene_root

	# 2. Update the visual data for existing slots
	for i in range(get_child_count()):
		var slot = get_child(i)
		if i < item_count:
			slot.display_item(items_array[i])
		else:
			slot.display_item(null) # Show as empty
	
	#update_container_size(needed_slots)
