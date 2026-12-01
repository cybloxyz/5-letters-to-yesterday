extends TextureButton

@export_file("*.tscn") var target_scene: String
@export var click_sound: AudioStream

func _ready() -> void:
	# Mengatur titik pusat animasi ke tengah tombol agar membesar/mengecil simetris
	pivot_offset = size / 2.0
	resized.connect(func(): pivot_offset = size / 2.0)
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	# Mencegah tombol diklik berkali-kali saat animasi berjalan
	disabled = true
	
	# 1. Putar suara melalui Autoload / root agar tidak terpotong saat ganti scene
	if click_sound:
		var sfx = AudioStreamPlayer.new()
		sfx.stream = click_sound
		get_tree().root.add_child(sfx)
		sfx.play()
		sfx.finished.connect(sfx.queue_free)
	
	# 2. Buat animasi bounce dengan Tween
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	
	# Mengecil sebentar lalu memantul kembali ke ukuran normal
	tween.tween_property(self, "scale", Vector2(0.85, 0.85), 0.08)
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)
	
	# 3. Tunggu animasi bounce selesai baru pindah scene
	await tween.finished
	
	if target_scene:
		# Gunakan SceneTransition.change_scene(target_scene) jika memakai Autoload transisi Anda
		get_tree().change_scene_to_file(target_scene)
