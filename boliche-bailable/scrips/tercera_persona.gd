
extends Node3D

@export var sensibilidad: float = 2.5
@export var distancia: float = 4.0
@export var altura: float = 1.2
@export var limite_vertical: float = 85.0

@export var radio_colision: float = 0.25
@export var margen_colision: float = 0.08
@export var velocidad_retorno: float = 8.0
@export var mascara_colision: int = 1

@onready var jugador: CharacterBody3D = get_parent() as CharacterBody3D
@onready var camara: Camera3D = $CamaraTercera

@export var velocidad_cambio_altura: float = 5.0

var altura_normal: float
var altura_objetivo: float

var angulo_horizontal: float = 0.0
var angulo_vertical: float = 0.0
var forma_colision: SphereShape3D
var distancia_actual: float = 4.0

func _ready() -> void:
	angulo_horizontal = jugador.global_rotation.y
	distancia_actual = distancia
	
	altura_normal = altura
	altura_objetivo = altura

	forma_colision = SphereShape3D.new()
	forma_colision.radius = radio_colision

func _process(delta: float) -> void:
	var stick: Vector2 = Input.get_vector(
		"camera_left",
		"camera_right",
		"camera_up",
        "camera_down"
	)

	angulo_horizontal -= stick.x * sensibilidad * delta
	angulo_vertical -= stick.y * sensibilidad * delta

	angulo_vertical = clampf(
		angulo_vertical,
		deg_to_rad(-limite_vertical),
		deg_to_rad(limite_vertical)
		
		
	)
	
	altura = move_toward(
	altura,
	altura_objetivo,
	velocidad_cambio_altura * delta
)

	actualizar_camara(delta)

func actualizar_camara(delta: float) -> void:
	var objetivo: Vector3 = jugador.global_position + Vector3(0.0, altura, 0.0)

	var direccion: Vector3 = Vector3(
		sin(angulo_horizontal) * cos(angulo_vertical),
		sin(angulo_vertical),
		cos(angulo_horizontal) * cos(angulo_vertical)
	)

	var desplazamiento: Vector3 = direccion * distancia

	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = forma_colision
	consulta.transform = Transform3D(Basis.IDENTITY, objetivo)
	consulta.motion = desplazamiento
	consulta.collision_mask = mascara_colision
	consulta.exclude = [jugador.get_rid()]
	consulta.collide_with_bodies = true
	consulta.collide_with_areas = false

	var espacio := get_world_3d().direct_space_state
	var resultado := espacio.cast_motion(consulta)

	var distancia_deseada := distancia

	if resultado.size() >= 2:
		if resultado[0] < 1.0:
			distancia_deseada = distancia * maxf(
				resultado[0] - margen_colision / distancia,
				0.0
			)

	if distancia_deseada < distancia_actual:
		distancia_actual = distancia_deseada
	else:
		distancia_actual = move_toward(
			distancia_actual,
			distancia_deseada,
			velocidad_retorno * delta
		)

	camara.global_position = objetivo + direccion * distancia_actual
	camara.look_at(objetivo, Vector3.UP)


func establecer_agachado(esta_agachado: bool, descenso: float) -> void:
	if esta_agachado:
		altura_objetivo = altura_normal - descenso
	else:
		altura_objetivo = altura_normal
