extends Node2D

const DIALOG_AWAL = preload("res://dialogue/pic.dialogue")
const DIALOG_AKHIR = preload("res://dialogue/pic2.dialogue")


func _ready() -> void:
	# 1. Tampilkan dialog awal dan simpan node balonnya ke dalam variabel
	# JANGAN gunakan 'await DialogueManager.dialogue_ended' di sini agar timer langsung jalan
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	
	# 2. Tunggu selama 20 detik (sambil dialog awal berjalan)
	await get_tree().create_timer(10.0).timeout
	
	# 3. Kill / hapus balon dialog awal jika pemain belum selesai membacanya
	if is_instance_valid(balon_awal):
		balon_awal.queue_free()
	
	# 4. Munculkan dialog akhir dan tunggu sampai pemain menyelesaikannya
	DialogueManager.show_dialogue_balloon(DIALOG_AKHIR, "start")
	await DialogueManager.dialogue_ended
	
	# 5. Pindah ke scene berikutnya
	SceneTransition.change_scene("res://scenes/grandma_2.tscn")
