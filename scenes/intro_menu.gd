extends Node2D

@onready var point_light: PointLight2D = $PointLight2D
@onready var btn_start: TextureButton = $TextureButton
@onready var btn_journal: TextureButton = $TextureButton2

func _ready() -> void:
	# Cahaya redup saat kursor tidak di atas tombol
	point_light.energy = 0.5
	
	# Hubungkan sinyal saat kursor masuk/keluar dari kedua tombol
	for btn in [btn_start, btn_journal]:
		btn.mouse_entered.connect(_on_button_hover.bind(true))
		btn.mouse_exited.connect(_on_button_hover.bind(false))

func _process(_delta: float) -> void:
	# Membuat cahaya selalu mengikuti posisi kursor dengan halus
	point_light.global_position = point_light.global_position.lerp(get_global_mouse_position(), 0.2)

func _on_button_hover(is_hovering: bool) -> void:
	# Animasi cahaya menjadi terang saat menyentuh tombol
	var target_energy = 1.5 if is_hovering else 0.5
	var tween = create_tween()
	tween.tween_property(point_light, "energy", target_energy, 0.2)
