extends Node2D

const DIALOG_AWAL = preload("res://dialogue/picnic.dialogue")
const DIALOG_AKHIR = preload("res://dialogue/akhir.dialogue")

func _ready() -> void:
	# 1. Simpan referensi balon dialog awal
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	
	# 2. Tunggu 20 detik (parameter 'false' memastikan timer tetap jalan meski game di-pause)
	await get_tree().create_timer(20.0, false).timeout
	print("Timer 20 detik selesai!")
	
	# 3. Hapus balon dialog awal jika masih ada di layar
	if is_instance_valid(balon_awal):
		balon_awal.queue_free()
		# Tunggu 1 frame agar balon lama benar-benar hilang sebelum balon baru muncul
		await get_tree().process_frame
	
	# 4. Munculkan dialog akhir dan tunggu sampai selesai
	DialogueManager.show_dialogue_balloon(DIALOG_AKHIR, "start")
	await DialogueManager.dialogue_ended
	print("Dialog akhir selesai, pindah scene...")
	
	# 5. Pindah ke scene berikutnya
	SceneTransition.change_scene("res://scenes/grandma_2.tscn")
