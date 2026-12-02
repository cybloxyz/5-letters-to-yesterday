extends TextureButton

@export_file("*.tscn") var target_scene: String
@export var click_sound: AudioStream

func _ready() -> void:
	pivot_offset = size / 2.0
	resized.connect(func(): pivot_offset = size / 2.0)
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	disabled = true
	
	if click_sound:
		var sfx = AudioStreamPlayer.new()
		sfx.stream = click_sound
		get_tree().root.add_child(sfx)
		sfx.play()
		sfx.finished.connect(sfx.queue_free)
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(0.85, 0.85), 0.08)
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)
	
	await tween.finished
	
	if target_scene:
		get_tree().change_scene_to_file(target_scene)
	else:
		# Aktifkan kembali tombol jika hanya mengganti halaman notes di scene ini
		disabled = false
