extends Node2D

const DIALOG_AWAL = preload("res://dialogue/endof.dialogue")
@onready var anim_sprite: AnimatedSprite2D = $minime/AnimatedSprite2D

func _ready() -> void:
	var balon_awal = DialogueManager.show_dialogue_balloon(DIALOG_AWAL, "start")
	$minime/AnimatedSprite2D.play("cr")

func mainkan_animasi(nama_animasi: String) -> void:
	anim_sprite.play(nama_animasi)
	
