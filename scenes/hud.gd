extends CanvasLayer

@onready var scroll = $InventoriBox/ScrollContainer
@onready var wadah_slot = $InventoriBox/ScrollContainer/HBoxContainer
@onready var btn_kiri = $InventoriBox/TombolKiri
@onready var btn_kanan = $InventoriBox/TombolKanan

# --- GAMBAR KOTAK & ITEM AWAL ---
# (Pastikan path GAMBAR_NORMAL, GAMBAR_PRESSED, dan GAMBAR_KEY sesuai di FileSystem Anda)
const GAMBAR_NORMAL = preload("res://assets/DEMO_Cozy_UI_Pack_doboui/Inventory/ItemSlots/ItemSlotsDefault/ItemSlot1.png")
const GAMBAR_PRESSED = preload("res://assets/DEMO_Cozy_UI_Pack_doboui/Inventory/ItemSlots/ItemSlotsSelected/ItemSlotSelected1.png")
const GAMBAR_KEY = preload("res://assets/Tak berjudul61_Dipulihkan_20261122082934.png")

var slot_terpilih: int = -1
var daftar_isi_slot: Array = ["", "", "", "", "", ""] # Menyimpan nama item di tiap slot (6 kotak)

func _ready() -> void:
	# 1. Sembunyikan HUD saat masih di layar Intro
	visible = false
	
	# 2. Pastikan ScrollContainer bisa digeser lewat kode tanpa memunculkan garis scrollbar
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	# 3. Sambungkan tombol geser kiri & kanan
	btn_kiri.pressed.connect(_on_kiri_diklik)
	btn_kanan.pressed.connect(_on_kanan_diklik)
	
	# 4. Siapkan semua kotak TextureRect dan wadah ikon di dalamnya
	var semua_kotak = wadah_slot.get_children()
	for i in range(semua_kotak.size()):
		var kotak: TextureRect = semua_kotak[i]
		
		# Kunci ukuran & mode gambar kotak agar tidak meluber menutupi tombol lain saat diganti
		kotak.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		kotak.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		kotak.custom_minimum_size = Vector2(80, 80)
		kotak.texture = GAMBAR_NORMAL
		kotak.mouse_filter = Control.MOUSE_FILTER_STOP
		kotak.gui_input.connect(_saat_kotak_diklik.bind(i))
		
		# Buat node TextureRect kecil di dalam kotak khusus untuk gambar ikon item (seperti key.png)
		var ikon = TextureRect.new()
		ikon.name = "IkonItem"
		ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ikon.set_anchors_preset(Control.PRESET_FULL_RECT)
		# Beri sedikit jarak (margin) agar ikon berada manis di tengah kotak
		ikon.offset_left = 15
		ikon.offset_top = 15
		ikon.offset_right = -15
		ikon.offset_bottom = -15
		ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE # Supaya klik tembus ke kotak utamanya
		kotak.add_child(ikon)
		
	# 5. Masukkan 1 item awal ("key") ke kotak pertama (index 0)
	tambah_item("key", GAMBAR_KEY)

func _process(delta: float) -> void:
	# Cek scene yang sedang aktif sekarang
	if get_tree().current_scene != null:
		var nama_scene = get_tree().current_scene.name
		# Munculkan HUD HANYA jika bukan di scene Intro
		if not nama_scene.to_lower().begins_with("intro"):
			visible = true
		else:
			visible = false

# --- FUNGSI KLIK KOTAK (PILIH / BATAL PILIH) ---
func _saat_kotak_diklik(event: InputEvent, nomor_kotak: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if slot_terpilih == nomor_kotak:
			slot_terpilih = -1 # Klik kedua -> batal memilih
		else:
			slot_terpilih = nomor_kotak # Klik pertama -> pilih kotak ini
			
		perbarui_gambar_kotak()

func perbarui_gambar_kotak() -> void:
	var semua_kotak = wadah_slot.get_children()
	for i in range(semua_kotak.size()):
		var kotak = semua_kotak[i]
		if i == slot_terpilih:
			kotak.texture = GAMBAR_PRESSED
		else:
			kotak.texture = GAMBAR_NORMAL

# --- TOMBOL GESER KIRI & KANAN ---
func _on_kiri_diklik() -> void:
	var target = max(0, scroll.scroll_horizontal - 85)
	var tween = create_tween()
	tween.tween_property(scroll, "scroll_horizontal", target, 0.15)

func _on_kanan_diklik() -> void:
	var target = scroll.scroll_horizontal + 85
	var tween = create_tween()
	tween.tween_property(scroll, "scroll_horizontal", target, 0.15)

# --- FUNGSI MENAMBAH ITEM KE SLOT KOSONG PERTAMA ---
func tambah_item(nama_item: String, tekstur_item: Texture2D) -> void:
	var semua_kotak = wadah_slot.get_children()
	for i in range(semua_kotak.size()):
		if daftar_isi_slot[i] == "":
			daftar_isi_slot[i] = nama_item
			var ikon = semua_kotak[i].get_node("IkonItem")
			ikon.texture = tekstur_item
			break
