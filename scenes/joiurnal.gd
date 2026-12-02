extends Node2D

@onready var daftar_notes: Array[Node2D] = [
	$notes1,
	$notes2,
	$notes3,
	$notes4,
	$notes5,
	$notes6
]

@onready var tombol_notes: Array[TextureButton] = [
	$TextureButton,
	$TextureButton2, # notes 1
	$TextureButton3, # notes 2
	$TextureButton4, # notes 3
	$TextureButton5, # notes 4
	$TextureButton6 # notes 5
]

func _ready() -> void:
	# Hubungkan setiap tombol ke indeks notes yang sesuai
	for i in range(tombol_notes.size()):
		tombol_notes[i].pressed.connect(_tampilkan_notes.bind(i))
	
	# Tampilkan notes 1 secara otomatis saat jurnal pertama kali dibuka
	_tampilkan_notes(0)

func _tampilkan_notes(indeks_aktif: int) -> void:
	for i in range(daftar_notes.size()):
		daftar_notes[i].visible = (i == indeks_aktif)
