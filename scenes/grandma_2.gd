extends Node2D

# File dialog untuk pembuka scene
const DIALOG_AWAL = preload("res://dialogue/kitchen.dialogue")

# File dialog khusus kertas (default: paper.dialogue, bisa diganti di Inspektur untuk scene lain)
@export var dialog_kertas: DialogueResource = preload("res://dialogue/paper3.dialogue")

@onready var player = find_child("Player")

var total_kertas: int = 0
var kertas_terkumpul: int = 0
var sudah_dialog_selesai: bool = false

func _ready() -> void:
	# 1. Hitung otomatis semua kertas (kedua jenis Area2D) yang masuk grup "paper" di scene ini
	total_kertas = get_tree().get_nodes_in_group("paper").size()
	
	# 2. Hubungkan sinyal dari Player & DialogueManager
	# 2. Hubungkan sinyal dari Player & DialogueManager secara aman
	if player:
		player.paper_diambil.connect(_on_player_paper_diambil)
	else:
		print("Peringatan: Node Player tidak ditemukan di scene ini!")

	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	
	# Tunggu 1 frame agar semua node siap
	await get_tree().process_frame
	
	# Kunci gerakan player saat dialog awal muncul
		# Baris 31: Kunci gerakan player saat dialog awal muncul
	if player:
		player.sedang_aksi = true
	DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")

func _on_player_paper_diambil() -> void:
	kertas_terkumpul += 1
	
	# Memanggil ~ kertas_1, ~ kertas_2, dst. dari file dialog_kertas (paper.dialogue)
	var judul_dialog = "kertas_" + str(kertas_terkumpul)
	DialogueManager.show_dialogue_balloon(dialog_kertas, judul_dialog)

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	# Bebaskan player agar bisa bergerak lagi setelah dialog ditutup
	if player:
		player.sedang_aksi = false

	
	# Jika semua kertas di scene ini sudah diambil & dialog akhir belum pernah muncul
	if kertas_terkumpul >= total_kertas and total_kertas > 0 and not sudah_dialog_selesai:
		sudah_dialog_selesai = true
		player.pintu_terkunci = false
		
		# Jeda singkat sebelum memunculkan dialog pintu terbuka
		await get_tree().create_timer(0.2).timeout
		player.sedang_aksi = true
		DialogueManager.show_dialogue_balloon(dialog_kertas, "paper_terkumpul")
