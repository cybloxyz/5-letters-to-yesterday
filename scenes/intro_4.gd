extends Node2D

func  _ready():
	$AnimationPlayer.play("fade-in")
	$AnimatedSprite2D.play("cry2")
	await get_tree().create_timer(5).timeout
	get_tree().change_scene_to_file("res://scenes/intro_key.tscn")
