extends CharacterBody2D

signal paper_diambil

const SPEED = 400.0

# Referensi keempat node AnimatedSprite2D
@onready var sprite_jump = $AnimatedSprite2D    # 1: jumpleft, jumpright
@onready var sprite_walk = $AnimatedSprite2D2   # 2: walkleft, walkright
@onready var sprite_idle = $AnimatedSprite2D3   # 3: idleleft, idleright
@onready var sprite_vert = $AnimatedSprite2D4   # 4: front, back, idlefront, idleback, take

# Referensi Label teks petunjuk interaksi
@onready var label_interaksi = $LabelInteraksi
# Tambahkan baris ini di bawah @onready var label_interaksi = $LabelInteraksi
@onready var lampu_player = $LampuPlayer


# Menyimpan arah terakhir ("left", "right", "front", "back")
var arah_terakhir = "front"

# Menyimpan arah kiri/kanan terakhir khusus untuk animasi jump
var arah_horizontal = "right"

var sedang_lompat = false
var sedang_aksi = false
var pintu_terkunci = true
var objek_di_dekat: Area2D = null

func _ready() -> void:
	label_interaksi.visible = false

func _physics_process(delta: float) -> void:
	# Hentikan gerakan dan ubah ke animasi idle saat sedang membaca dialog / melakukan aksi
	if sedang_aksi:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animasi(Vector2.ZERO)
		return

	# Ambil input 4 arah (Panah Atas, Bawah, Kiri, Kanan)
	var input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Catat arah terakhir (disesuaikan dengan arah jalan Anda: atas = back, bawah = front)
	if input_vector.x > 0:
		arah_terakhir = "right"
		arah_horizontal = "right"
	elif input_vector.x < 0:
		arah_terakhir = "left"
		arah_horizontal = "left"
	elif input_vector.y < 0:
		arah_terakhir = "back"  # Jalan ke atas (punggung terlihat)
	elif input_vector.y > 0:
		arah_terakhir = "front" # Jalan ke bawah (wajah terlihat)

	# Cek tombol E (interact) saat dekat pintu, paper, atau item
	if Input.is_action_just_pressed("interact") and objek_di_dekat != null and not sedang_lompat:
		lakukan_interaksi()
		return

	# Cek tombol lompat (Spasi / Enter)
	if Input.is_action_just_pressed("ui_accept") and not sedang_lompat:
		mulai_lompat()

	# Terapkan pergerakan
	velocity = input_vector * SPEED
	move_and_slide()
	
	# Atur animasi
	update_animasi(input_vector)

func lakukan_interaksi() -> void:
	if is_instance_valid(objek_di_dekat):
		# 1. Interaksi Pintu
		if objek_di_dekat.is_in_group("pintu"):
			if pintu_terkunci:
				label_interaksi.text = "Locked! Read all papers"
				return
			
			label_interaksi.visible = false
			if objek_di_dekat.has_method("buka"):
				objek_di_dekat.buka()
			return
			
		# 2. Interaksi Paper
		elif objek_di_dekat.is_in_group("paper"):
			label_interaksi.visible = false
			sedang_aksi = true
			update_animasi(Vector2.ZERO)
			
			if objek_di_dekat.has_method("ambil"):
				objek_di_dekat.ambil()
			else:
				objek_di_dekat.queue_free()
				
			objek_di_dekat = null
			paper_diambil.emit()
			return
			
		# 3. Interaksi Item Biasa
		elif objek_di_dekat.is_in_group("item"):
			label_interaksi.visible = false
			objek_di_dekat.queue_free()
			
			if objek_di_dekat.get("file_dialog") != null:
				sedang_aksi = true # Kunci gerakan player
				update_animasi(Vector2.ZERO)
				DialogueManager.dialogue_ended.connect(_on_npc_dialogue_ended, CONNECT_ONE_SHOT)
				DialogueManager.show_dialogue_balloon(objek_di_dekat.file_dialog, objek_di_dekat.judul_dialog)
				return
				
			# Jika NPC punya target_scene -> langsung pindah scene
			elif objek_di_dekat.get("target_scene") != "":
				get_tree().change_scene_to_file(objek_di_dekat.target_scene)
				return

		# 4. Interaksi NPC (Dialog ATAU Pindah Scene)
		elif objek_di_dekat.is_in_group("NPC"):
			label_interaksi.visible = false
			
			# Jika NPC punya file dialog -> jalankan dialog
			if objek_di_dekat.get("file_dialog") != null:
				sedang_aksi = true # Kunci gerakan player
				update_animasi(Vector2.ZERO)
				DialogueManager.dialogue_ended.connect(_on_npc_dialogue_ended, CONNECT_ONE_SHOT)
				DialogueManager.show_dialogue_balloon(objek_di_dekat.file_dialog, objek_di_dekat.judul_dialog)
				return
				
			# Jika NPC punya target_scene -> langsung pindah scene
			elif objek_di_dekat.get("target_scene") != "":
				get_tree().change_scene_to_file(objek_di_dekat.target_scene)
				return
			
		objek_di_dekat = null
		
	sedang_aksi = false

# Fungsi tambahan untuk membuka kunci gerakan player setelah dialog NPC selesai
func _on_npc_dialogue_ended(_resource: DialogueResource) -> void:
	sedang_aksi = false

func update_animasi(input_vector: Vector2) -> void:
	# 1. Sembunyikan semua sprite terlebih dahulu
	sprite_jump.visible = false
	sprite_walk.visible = false
	sprite_idle.visible = false
	sprite_vert.visible = false

	# 2. Jika sedang melompat -> pakai AnimatedSprite2D (1)
	if sedang_lompat:
		sprite_jump.visible = true
		sprite_jump.play("jump" + arah_horizontal)
		return

	# 3. Jika sedang bergerak
	if input_vector != Vector2.ZERO:
		# Gerak kiri/kanan (atau serong) -> pakai AnimatedSprite2D2 (2)
		if input_vector.x != 0:
			sprite_walk.visible = true
			sprite_walk.play("walk" + arah_horizontal)
			
		# Gerak ke atas (up) -> pakai AnimatedSprite2D4 (4) animasi "back"
		elif input_vector.y < 0:
			sprite_vert.visible = true
			sprite_vert.play("back")
			
		# Gerak ke bawah (down) -> pakai AnimatedSprite2D4 (4) animasi "front"
		elif input_vector.y > 0:
			sprite_vert.visible = true
			sprite_vert.play("front")

	# 4. Jika diam (termasuk saat dialog muncul) -> pisahkan antara sprite 3 (kiri/kanan) dan sprite 4 (depan/belakang)
	else:
		if arah_terakhir == "left" or arah_terakhir == "right":
			sprite_idle.visible = true
			sprite_idle.play("idle" + arah_terakhir)
		else:
			sprite_vert.visible = true
			sprite_vert.play("idle" + arah_terakhir)

func mulai_lompat() -> void:
	sedang_lompat = true
	await get_tree().create_timer(1).timeout
	sedang_lompat = false

func _on_ambil_area_entered(area: Area2D) -> void:
	if area.is_in_group("pintu"):
		objek_di_dekat = area
		if pintu_terkunci:
			label_interaksi.text = "[E] Locked"
		else:
			label_interaksi.text = "[E] to Enter"
		label_interaksi.visible = true
	elif area.is_in_group("paper"):
		objek_di_dekat = area
		label_interaksi.text = "[E] to Read"
		label_interaksi.visible = true
	elif area.is_in_group("pintu2"):
		objek_di_dekat = area
		label_interaksi.text = "[E] to Enter"
		label_interaksi.visible = true
	elif area.is_in_group("item"):
		objek_di_dekat = area
		label_interaksi.text = "[E] to Interact"
		label_interaksi.visible = true
	elif area.is_in_group("aim"):
		objek_di_dekat = area
		label_interaksi.text = "[E] to Interact"
		label_interaksi.visible = false
	elif area.is_in_group("NPC"):
		objek_di_dekat = area
		label_interaksi.text = "[E] to Talk"
		label_interaksi.visible = true

func _on_ambil_area_exited(area: Area2D) -> void:
	if area == objek_di_dekat:
		objek_di_dekat = null
		label_interaksi.visible = false

# --- KONTROL LAMPU AREA GELAP ---
func nyalakan_lampu(kekuatan: float = 0.5) -> void:
	var tween = create_tween()
	tween.tween_property(lampu_player, "energy", kekuatan, 0.2)

func matikan_lampu() -> void:
	var tween = create_tween()
	tween.tween_property(lampu_player, "energy", 0.0, 0.2)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("aim"):
		# Pastikan tidak memicu dialog ganda jika sedang beraksi
		if sedang_aksi:
			return
			
		# Kunci gerakan player selama dialog berjalan dan ubah ke idle
		sedang_aksi = true
		update_animasi(Vector2.ZERO)
		
		# Hubungkan sinyal selesai dialog untuk membuka kunci gerakan kembali
		DialogueManager.dialogue_ended.connect(_on_npc_dialogue_ended, CONNECT_ONE_SHOT)
		
		# Ambil file_dialog dan judul_dialog langsung dari node area "aim" tersebut
		if area.get("file_dialog") != null:
			DialogueManager.show_dialogue_balloon(area.file_dialog, area.judul_dialog)
		else:
			sedang_aksi = false
