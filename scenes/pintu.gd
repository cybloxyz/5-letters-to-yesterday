extends Area2D

# Isi dengan path scene tujuan (contoh: res://scene1.tscn)
# Kosongkan jika pintu ini tidak mengarah ke mana-mana / hanya dialog
@export_file("*.tscn") var scene_tujuan: String = ""

# Opsional: Jika ingin pintu memunculkan dialog khusus (misal pintu buntu/terkunci)
@export var file_dialog: DialogueResource
@export var judul_dialog_pintu: String = ""

func buka() -> void:
	# 1. Jika pintu ini punya scene tujuan -> pindah ke scene tersebut
	if scene_tujuan != "":
		get_tree().change_scene_to_file(scene_tujuan)
	
	# 2. Jika pintu buntu / hanya memicu dialog -> tampilkan dialognya
	elif file_dialog != null and judul_dialog_pintu != "":
		var player = get_tree().get_first_node_in_group("player") # atau get_parent().get_node("Player")
		if player:
			player.sedang_aksi = true
		DialogueManager.show_dialogue_balloon(file_dialog, judul_dialog_pintu)
