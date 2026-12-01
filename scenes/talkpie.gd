extends Area2D

# Isi file dialog jika NPC ini untuk diajak bicara
@export var file_dialog: DialogueResource
@export var judul_dialog: String = "start"

# Isi path scene (misal: "res://scenes/toko.tscn") jika NPC ini untuk pindah scene
@export_file("*.tscn") var target_scene: String = ""
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

func mainkan_animasi(nama_animasi: String) -> void:
	anim_sprite.play(nama_animasi)
