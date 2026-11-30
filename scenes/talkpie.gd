extends Area2D

# Isi file dialog jika NPC ini untuk diajak bicara
@export var file_dialog: DialogueResource
@export var judul_dialog: String = "start"

# Isi path scene (misal: "res://scenes/toko.tscn") jika NPC ini untuk pindah scene
@export_file("*.tscn") var target_scene: String = ""
