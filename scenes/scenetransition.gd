extends CanvasLayer

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var color_rect: ColorRect = $ColorRect

func _ready() -> void:
	# Pastikan layar transparan dan tidak memblokir klik mouse
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(target_path: String) -> void:
	# 1. Jalankan animasi layar menjadi gelap
	anim_player.play("fade_in")
	await anim_player.animation_finished
	
	# 2. Pindah ke scene tujuan setelah layar tertutup penuh
	get_tree().change_scene_to_file(target_path)
	
	# 3. Jalankan animasi secara mundur agar layar kembali terang
	anim_player.play_backwards("fade_in")
	await anim_player.animation_finished
