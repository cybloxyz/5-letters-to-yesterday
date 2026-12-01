extends Area2D

@export var file_dialog: DialogueResource
@export var judul_dialog: String = "start"
@export_file("*.tscn") var target_scene: String = ""

var sudah_dipicu: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not sudah_dipicu:
		sudah_dipicu = true
		if file_dialog != null:
			body.sedang_aksi = true
			DialogueManager.dialogue_ended.connect(body._on_npc_dialogue_ended, CONNECT_ONE_SHOT)
			DialogueManager.show_dialogue_balloon(file_dialog, judul_dialog)
