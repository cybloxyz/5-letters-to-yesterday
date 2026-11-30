extends Area2D

func ambil() -> void:
	# Hilangkan kertas dan matikan deteksi agar tidak bisa diambil 2x
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	queue_free()
