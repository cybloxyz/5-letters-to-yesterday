extends Node2D

@onready var point_light: PointLight2D = $PointLight2D
@onready var btn_start: TextureButton = $TextureButton
@onready var btn_journal: TextureButton = $TextureButton2
@onready var halaman_awal: Sprite2D = $HalamanAwal
@onready var halaman_tamat: Node2D = $HalamanTamat

func _ready() -> void:
	# Cek status tamat dari script Autoload Global
	if Global.game_tamat:
		halaman_awal.visible = false
		halaman_tamat.visible = true
		btn_journal.visible = true
	else:
		halaman_awal.visible = true
		halaman_tamat.visible = false
		btn_journal.visible = false

	# Cahaya redup saat kursor tidak di atas tombol
	point_light.energy = 0.5
	
	# Hubungkan sinyal saat kursor masuk/keluar dari kedua tombol
	for btn in [btn_start, btn_journal]:
		btn.mouse_entered.connect(_on_button_hover.bind(true))
		btn.mouse_exited.connect(_on_button_hover.bind(false))

	# Hubungkan klik tombol journal jika belum dihubungkan lewat editor
	if not btn_journal.pressed.is_connected(_on_btn_journal_pressed):
		btn_journal.pressed.connect(_on_btn_journal_pressed)

func _process(_delta: float) -> void:
	# Membuat cahaya selalu mengikuti posisi kursor dengan halus
	point_light.global_position = point_light.global_position.lerp(get_global_mouse_position(), 0.2)

func _on_button_hover(is_hovering: bool) -> void:
	# Animasi cahaya menjadi terang saat menyentuh tombol
	var target_energy = 1.5 if is_hovering else 0.5
	var tween = create_tween()
	tween.tween_property(point_light, "energy", target_energy, 0.2)

func _on_btn_journal_pressed() -> void:
	# Ganti path di bawah sesuai nama file scene jurnal kamu
	get_tree().change_scene_to_file("res://journal.tscn")
