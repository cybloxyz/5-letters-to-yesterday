extends Node2D

const DIALOG_AWAL = preload("res://dialogue/grandma.dialogue")

func _ready() -> void:
	DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
