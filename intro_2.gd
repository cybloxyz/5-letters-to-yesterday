extends Node2D

func  _ready():
	$AnimationPlayer.play("fade-in")
	$AnimatedSprite2D.play("cry")
	await get_tree().create_timer(5).timeout
	SceneTransition.change_scene("res://scenes/intro_3.tscn")
