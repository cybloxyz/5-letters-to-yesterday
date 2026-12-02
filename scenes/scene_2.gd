extends Node2D

# File dialog untuk pembuka scene
const DIALOG_AWAL = preload("res://dialogue/un.dialogue")

# File dialog khusus kertas (default: paper.dialogue, bisa diganti di Inspektur untuk scene lain)
@export var dialog_kertas: DialogueResource = preload("res://dialogue/paper2.dialogue")

@onready var player = find_child("Player")

# Referensi node visual yang akan dimunculkan
@onready var color_rect = $ColorRect
@onready var paper_tampil = $paper4
@onready var sprite_bawah = $Sprite2D3
@onready var sprite_2 = $Sprite2D2

var total_kertas: int = 0
var kertas_terkumpul: int = 0
var sudah_dialog_selesai: bool = false
var sedang_tampil_foto: bool = false

func _ready() -> void:
	# Pastikan semua elemen tampilan tersembunyi di awal
	_atur_visibilitas_tampilan(false)
	
	# 1. Hitung otomatis semua kertas yang masuk grup "paper" di scene ini
	total_kertas = get_tree().get_nodes_in_group("paper").size()
	
	# 2. Hubungkan sinyal dari Player & DialogueManager secara aman
	if player:
		player.paper_diambil.connect(_on_player_paper_diambil)
	else:
		print("Peringatan: Node Player tidak ditemukan di scene ini!")

	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	
	# Tunggu 1 frame agar semua node siap
	await get_tree().process_frame
	
	# Kunci gerakan player saat dialog awal muncul
	if player:
		player.sedang_aksi = true
	DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")

func _on_player_paper_diambil() -> void:
	kertas_terkumpul += 1
	
	# Memanggil ~ kertas_1, ~ kertas_2, dst. dari file dialog_kertas
	var judul_dialog = "kertas_" + str(kertas_terkumpul)
	DialogueManager.show_dialogue_balloon(dialog_kertas, judul_dialog)

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	# Jika semua kertas di scene ini sudah diambil & dialog akhir belum pernah muncul
	if kertas_terkumpul >= total_kertas and total_kertas > 0 and not sudah_dialog_selesai:
		sudah_dialog_selesai = true
		if player:
			player.pintu_terkunci = false
		
		# Jeda singkat sebelum memunculkan dialog pintu terbuka
		await get_tree().create_timer(0.2).timeout
		if player:
			player.sedang_aksi = true
		DialogueManager.show_dialogue_balloon(dialog_kertas, "paper_terkumpul")
		return

	# Jika dialog "paper_terkumpul" baru saja selesai ditutup, tampilkan foto & surat
	if sudah_dialog_selesai and not sedang_tampil_foto and kertas_terkumpul >= total_kertas:
		sedang_tampil_foto = true
		_atur_visibilitas_tampilan(true)
		if player:
			player.sedang_aksi = true # Kunci player selama melihat foto
		return

	# Bebaskan player agar bisa bergerak lagi setelah dialog biasa ditutup
	if player and not sedang_tampil_foto:
		player.sedang_aksi = false

func _input(event: InputEvent) -> void:
	# Cek jika tampilan sedang muncul dan pemain melakukan klik kiri mouse atau sentuh layar
	if sedang_tampil_foto:
		if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
			sedang_tampil_foto = false
			_atur_visibilitas_tampilan(false)
			if player:
				player.sedang_aksi = false # Bebaskan kembali gerakan player
			get_viewport().set_input_as_handled()

# Fungsi pembantu untuk mengubah visible semua node sekaligus
func _atur_visibilitas_tampilan(status: bool) -> void:
	if color_rect: color_rect.visible = status
	if paper_tampil: paper_tampil.visible = status
	if sprite_bawah: sprite_bawah.visible = status
	if sprite_2: sprite_2.visible = status
