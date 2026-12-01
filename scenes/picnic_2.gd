extends Node2D

const DIALOG_AWAL = preload("res://dialogue/pic.dialogue")


func _ready() -> void:
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	
