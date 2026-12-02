extends CanvasLayer

@onready var btn_1: TextureButton = $TextureButton
@onready var btn_2: TextureButton = $TextureButton2

# Daftar nama scene yang TIDAK menampilkan HUD (sesuaikan dengan nama file .tscn Anda)
var daftar_scene_sembunyi = ["intro_menu", "intro_3", "intro_4", "Intro", "intro_2", "intro_key", "ending", "recipe", "joiurnal", "howto"]

# Status lampu untuk toggle (nyala/mati)
var lampu_menyala: bool = false

func _ready() -> void:
	# Hubungkan sinyal tombol ditekan ke fungsi
	btn_1.pressed.connect(_on_button_pressed.bind(btn_1))
	btn_2.pressed.connect(_on_button_pressed.bind(btn_2))

func _process(_delta: float) -> void:
	var scene_sekarang = get_tree().current_scene
	if scene_sekarang != null:
		# Ambil nama file scene tanpa ekstensi (misal: "intro_menu", "main", "scene_1")
		var nama_scene = scene_sekarang.scene_file_path.get_file().get_basename()
		
		# Sembunyikan HUD jika berada di daftar scene intro/menu, tampilkan jika tidak
		visible = not (nama_scene in daftar_scene_sembunyi)

func _on_button_pressed(tombol: TextureButton) -> void:
	# 1. Atur pivot ke tengah agar membesar/mengecil dari pusat tombol
	tombol.pivot_offset = tombol.size / 2.0
	
	# 2. Buat animasi bounce dengan Tween
	var tween = create_tween()
	tween.tween_property(tombol, "scale", Vector2(1.2, 1.2), 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(tombol, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	
	# 3. Cari node Player dan nyalakan/matikan PointLight2D
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		lampu_menyala = !lampu_menyala
		if lampu_menyala:
			player.nyalakan_lampu(1.2)
		else:
			player.matikan_lampu()
