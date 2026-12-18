
extends Camera3D

@export var sensibilidad: float = 2.5
@export var limite_vertical: float = 89.9

@onready var jugador: CharacterBody3D = get_parent().get_parent() as CharacterBody3D

var angulo_vertical: float = 0.0

func _process(delta: float) -> void:
	var stick: Vector2 = Input.get_vector(
		"camera_left",
		"camera_right",
		"camera_up",
        "camera_down"
	)

	jugador.rotation.y -= stick.x * sensibilidad * delta

	angulo_vertical -= stick.y * sensibilidad * delta

	angulo_vertical = clampf(
		angulo_vertical,
		deg_to_rad(-limite_vertical),
		deg_to_rad(limite_vertical)
	)

	rotation.x = angulo_vertical
