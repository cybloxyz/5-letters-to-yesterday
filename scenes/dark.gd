extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("nyalakan_lampu"):
		body.nyalakan_lampu(1.2)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("matikan_lampu"):
		body.matikan_lampu()
