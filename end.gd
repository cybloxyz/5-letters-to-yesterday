extends Node2D

const DIALOG_AWAL = preload("res://dialogue/endof.dialogue")

func _ready() -> void:
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	$StaticBody2D/AnimatedSprite2D.play("cr")
	
