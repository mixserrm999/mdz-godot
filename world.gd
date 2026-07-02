extends Node2D


@onready var player := $Player as Player
@onready var inventory_ui := $CanvasLayer/InventoryUI


func _ready() -> void:
	inventory_ui.visible = false
	inventory_ui.setup(player)
