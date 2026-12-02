extends Node2D

# Ganti path ini sesuai dengan nama scene berikutnya
@export_file("*.tscn") var next_scene: String = "res://scenes/Intro.tscn"

func _input(event: InputEvent) -> void:
	# Mengecek apakah pemain mengklik tombol kiri mouse atau menyentuh layar
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().change_scene_to_file(next_scene)
