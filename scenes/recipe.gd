extends Node2D

@export var next_scene_path: String = "res://scenes/grandmapie.tscn"
@export var durasi_try_again: float = 1.2

# Semua key pakai bahasa Inggris huruf kecil
var resep_target: Dictionary = {
	"egg": 2,
	"honey": 3,
	"apple": 5,
	"wheat": 3,
	"water": 2,
	"nut": 1,
}

var progres_bahan: Dictionary = {}
var _sedang_pindah_scene: bool = false
var _try_token: int = 0

@onready var sfx_klik: AudioStreamPlayer = get_node_or_null("sfx_klik")
@onready var sfx_error: AudioStreamPlayer = get_node_or_null("sfx_error")
@onready var label_try: Label = find_child("try", true, false) as Label

func _ready() -> void:
	if sfx_klik == null:
		push_warning("Node 'sfx_klik' (AudioStreamPlayer) tidak ditemukan!")
	if sfx_error == null:
		push_warning("Node 'sfx_error' (AudioStreamPlayer) tidak ditemukan!")
	if label_try == null:
		push_warning("Node Label bernama 'try' tidak ditemukan!")
	else:
		label_try.text = "TRY AGAIN"
		label_try.visible = false

	_reset_progres()

	# Tunggu 1 frame agar ukuran VBoxContainer/HBoxContainer selesai dihitung
	await get_tree().process_frame

	for tombol in find_children("*", "TextureButton", true, false):
		tombol.pivot_offset = tombol.size / 2.0
		tombol.button_down.connect(_saat_ditekan.bind(tombol))
		tombol.button_up.connect(_saat_dilepas.bind(tombol))
		tombol.pressed.connect(_saat_bahan_dipilih.bind(tombol))

func _reset_progres() -> void:
	for bahan in resep_target.keys():
		progres_bahan[bahan] = 0
	print("Progres direset ke 0.")

func _tampilkan_try_again() -> void:
	if label_try == null:
		return

	_try_token += 1
	var token_saat_ini: int = _try_token

	label_try.text = "TRY AGAIN"
	label_try.visible = true

	await get_tree().create_timer(durasi_try_again).timeout

	# Pastikan tidak menyembunyikan label jika baru saja terpicu lagi
	if token_saat_ini == _try_token and is_instance_valid(label_try):
		label_try.visible = false

func _putar_suara(player: AudioStreamPlayer) -> void:
	if player == null:
		return
	if player.stream == null:
		push_warning("AudioStreamPlayer '%s' belum diisi Stream audionya!" % player.name)
		return
	player.stop()
	player.play()

func _saat_ditekan(tombol: TextureButton) -> void:
	var tween = create_tween()
	tween.tween_property(tombol, "scale", Vector2(0.85, 0.85), 0.08).set_trans(Tween.TRANS_SINE)

func _saat_dilepas(tombol: TextureButton) -> void:
	var tween = create_tween()
	tween.tween_property(tombol, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _saat_bahan_dipilih(tombol: TextureButton) -> void:
	if _sedang_pindah_scene:
		return

	if not tombol.has_meta("ingredient_id"):
		push_warning("Tombol '%s' tidak punya metadata 'ingredient_id'." % tombol.name)
		return

	var id_bahan: String = str(tombol.get_meta("ingredient_id")).strip_edges().to_lower()
	if not resep_target.has(id_bahan):
		push_warning("ingredient_id '%s' pada '%s' tidak ada di resep_target." % [id_bahan, tombol.name])
		return

	var target: int = resep_target[id_bahan]
	var jumlah_baru: int = int(progres_bahan.get(id_bahan, 0)) + 1

	# Kalau melebihi target: bunyi error, reset hitungan, dan munculkan TRY AGAIN
	if jumlah_baru > target:
		_putar_suara(sfx_error)
		_reset_progres()
		_tampilkan_try_again()
		return

	# Kalau masih valid: update hitungan dan bunyi klik
	progres_bahan[id_bahan] = jumlah_baru
	_putar_suara(sfx_klik)
	print("%s: %d / %d" % [id_bahan, jumlah_baru, target])

	if _apakah_resep_selesai():
		_sedang_pindah_scene = true
		await get_tree().create_timer(0.35).timeout
		get_tree().change_scene_to_file(next_scene_path)

func _apakah_resep_selesai() -> bool:
	for bahan in resep_target.keys():
		if int(progres_bahan.get(bahan, 0)) < int(resep_target[bahan]):
			return false
	return true
