extends Node

var pemutar_musik: AudioStreamPlayer
var tween_musik: Tween
var lagu_target: AudioStream

# Pengaturan durasi transisi (dalam detik) dan volume normal
const DURASI_FADE = 1.0
const VOLUME_NORMAL = 0.0
const VOLUME_SENYAP = -40.0 # Gunakan -40 dB (bukan -80 dB) agar perubahan volume terdengar mulus

# 1. Lokasi file audio BGM
const BGM_A = preload("res://assets/music/Ducks In A Pond.ogg")
const BGM_B = preload("res://assets/music/Cuddle Clouds.ogg")
const BGM_C = preload("res://assets/music/Whispering Woods.ogg")

# 2. Daftar scene untuk BGM A
const KELOMPOK_A = ["intro_menu.tscn", "Intro.tscn", "intro_2.tscn", "intro_3.tscn", "intro_4.tscn", "key.tscn"]

# 3. Daftar scene untuk BGM B
const KELOMPOK_B = ["Main.tscn", "scene_1.tscn", "scene_2.tscn", "scene_3.tscn", "grandma.tscn", "grandmapie.tscn", "grandma_2.tscn", "picnic.tscn", "recipe.tscn", "garden.tscn", "joiurnal.tscn"]

func _ready() -> void:
	pemutar_musik = AudioStreamPlayer.new()
	pemutar_musik.volume_db = VOLUME_SENYAP
	add_child(pemutar_musik)

func _process(_delta: float) -> void:
	if get_tree().current_scene == null:
		return
		
	var nama_scene = get_tree().current_scene.scene_file_path.get_file()
	
	if nama_scene in KELOMPOK_A:
		putar_lagu(BGM_A)
	elif nama_scene in KELOMPOK_B:
		putar_lagu(BGM_B)
	else:
		putar_lagu(BGM_C)

func putar_lagu(lagu_baru: AudioStream) -> void:
	# Cegah pemanggilan ulang jika lagu target sudah sama atau sedang diproses
	if lagu_target == lagu_baru:
		return
		
	lagu_target = lagu_baru
	
	# Hentikan animasi fade sebelumnya jika perpindahan scene terjadi sangat cepat
	if tween_musik and tween_musik.is_valid():
		tween_musik.kill()
	
	# Jika ada lagu yang sedang berputar, buat tween untuk FADE OUT dulu
	if pemutar_musik.playing:
		tween_musik = create_tween()
		tween_musik.tween_property(pemutar_musik, "volume_db", VOLUME_SENYAP, DURASI_FADE)
		tween_musik.tween_callback(_mulai_lagu_baru.bind(lagu_baru))
	else:
		# Jika belum ada musik sama sekali, langsung mulai dan FADE IN
		_mulai_lagu_baru(lagu_baru)


func _mulai_lagu_baru(lagu_baru: AudioStream) -> void:
	pemutar_musik.stream = lagu_baru
	pemutar_musik.volume_db = VOLUME_SENYAP
	pemutar_musik.play()
	
	tween_musik = create_tween()
	tween_musik.tween_property(pemutar_musik, "volume_db", VOLUME_NORMAL, DURASI_FADE)
