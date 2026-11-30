extends TextureButton

# Variabel agar path scene bisa dipilih langsung lewat Inspector
@export_file("*.tscn") var target_scene: String

func _ready() -> void:
	# Menghubungkan sinyal 'pressed' ke fungsi _on_pressed secara otomatis
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if target_scene != "":
		SceneTransition.change_scene(target_scene)
	else:
		print("Target scene belum diatur di Inspector!")
