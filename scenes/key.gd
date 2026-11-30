extends Node2D

func  _ready():
	$AnimationPlayer.play("rotate")
	$AnimationPlayer2.play("fade")
	$AudioStreamPlayer2D.play()
	await get_tree().create_timer(5).timeout
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
