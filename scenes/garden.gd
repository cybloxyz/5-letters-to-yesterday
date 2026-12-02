extends Node2D

const DIALOG_AWAL = preload("res://garden.dialogue")

func _ready() -> void:
	DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	$StaticBody2D2/AnimatedSprite2D.play("default")
	$StaticBody2D/Sprite2D.play("default")
