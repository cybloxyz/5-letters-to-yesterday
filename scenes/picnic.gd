extends Node2D

const DIALOG_AWAL = preload("res://dialogue/picnic.dialogue")
func _ready() -> void:
	# 1. Simpan referensi balon dialog awal
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
