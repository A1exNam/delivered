extends Node

func _ready() -> void:
	var sky := Sprite2D.new()
	sky.texture = Art.ITEMS["world/sky"][0]
	sky.position = Vector2(640, 360)
	sky.scale = Vector2(4,4)
	$WorldRoot.add_child(sky)
	print("Imported ", Art.ITEMS.size(), " textures and ", preload("res://audio/clips.gd").SOUNDS.size(), " clips.")
