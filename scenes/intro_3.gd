extends Node2D

func  _ready():
	$AnimationPlayer.play("fade-in")
	await get_tree().create_timer(3).timeout
	SceneTransition.change_scene("res://scenes/intro_4.tscn")
