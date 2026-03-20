@tool
extends PanelContainer

# Use get_node_or_null to avoid errors if the script runs 
# before the scene is fully instantiated in the editor.
@onready var icon_rect = get_node_or_null("TextureRect")
@onready var qty_label = get_node_or_null("Label")
@onready var highlight = $SelectionHighlight

func _ready():
	# Connect focus signals to ourselves
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)


func _on_focus_entered():
	highlight.show()

func _on_focus_exited():
	highlight.hide()

#func display_item(item_data):
	#if item_data == null:
		#icon_rect.texture = null
		#qty_label.text = ""
	#else:
		#icon_rect.texture = item_data.icon
		#qty_label.text = str(item_data.quantity)
#
#func display_item(item_data):
	#if item_data == null:
		## Keep the slot visible (the StyleBox), but hide the item icon
		#icon_rect.texture = null 
	#else:
		## For testing, you can load a placeholder image
		#icon_rect.texture = load("res://icon.svg") # Or your item's texture

func display_item(item_data):
	# If we are in the editor and the node isn't found yet, try to find it manually
	if not icon_rect:
		icon_rect = get_node_or_null("TextureRect")
		
	if icon_rect == null:
		return

	if item_data == null:
		# This is your "empty" slot visual
		icon_rect.texture = null
	#else:
		# This is your "filled" slot visual
		# For now, we'll use the Godot icon as a placeholder
		#icon_rect.texture = load("res://icon.svg")
		#print('No texture for item slot.')
