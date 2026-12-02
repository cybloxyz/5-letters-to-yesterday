extends StaticBody2D

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

func mainkan_animasi(nama_animasi: String) -> void:
	if anim_sprite:
		anim_sprite.play(nama_animasi)
