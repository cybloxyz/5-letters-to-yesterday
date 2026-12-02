extends Node2D

func _ready() -> void:
	$AnimationPlayer.play("end")
	
	# Tunggu sampai animasi "end" benar-benar selesai diputar
	await $AnimationPlayer.animation_finished
	await get_tree().create_timer(3.0).timeout
	
	Global.game_tamat = true
	get_tree().change_scene_to_file("res://scenes/intro_menu.tscn")
