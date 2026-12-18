
extends CharacterBody3D

@export var velocidad_caminar: float = 6.5
@export var velocidad_agachado: float = 2.5
@export var velocidad_rotacion: float = 10.0
@export var aceleracion: float = 30.0
@export var fuerza_salto: float = 5.0
@export var gravedad: float = 15.0

@onready var camara_primera: Camera3D = $cabeza/CamaraPrimera
@onready var brazo_tercera: Node3D = $BrazoTercera
@onready var camara_tercera: Camera3D = $BrazoTercera/CamaraTercera
@onready var cuerpo: MeshInstance3D = $MeshInstance3D

@onready var cabeza: Node3D = $cabeza

@export var descenso_camara: float = 0.25
@export var velocidad_descenso_camara: float = 5.0

var primera_persona := true
var agachado := false

var altura_cabeza_normal: float
var altura_cabeza_objetivo: float

func _ready() -> void:
	altura_cabeza_normal = cabeza.position.y
	altura_cabeza_objetivo = altura_cabeza_normal
	cambiar_perspectiva(true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_toggle"):
		cambiar_perspectiva(not primera_persona)

func cambiar_perspectiva(primera: bool) -> void:
	primera_persona = primera

	camara_primera.current = primera_persona
	camara_tercera.current = not primera_persona

	camara_primera.set_process(primera_persona)
	brazo_tercera.set_process(not primera_persona)

	cuerpo.visible = not primera_persona

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("crouch"):
		agachado = not agachado

		if agachado:
			altura_cabeza_objetivo = altura_cabeza_normal - descenso_camara
		else:
			altura_cabeza_objetivo = altura_cabeza_normal

		brazo_tercera.call("establecer_agachado", agachado, descenso_camara)

		cabeza.position.y = move_toward(
			cabeza.position.y,
			altura_cabeza_objetivo,
			velocidad_descenso_camara * delta
	)

	var entrada: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
        "move_back"
	)

	var camara_activa: Camera3D

	if primera_persona:
		camara_activa = camara_primera
	else:
		camara_activa = camara_tercera

	var adelante: Vector3 = -camara_activa.global_basis.z
	adelante.y = 0.0
	adelante = adelante.normalized()

	var derecha: Vector3 = camara_activa.global_basis.x
	derecha.y = 0.0
	derecha = derecha.normalized()

	var direccion: Vector3 = (
		derecha * entrada.x
		- adelante * entrada.y
	)

	if direccion.length_squared() > 1.0:
		direccion = direccion.normalized()

	var velocidad_actual := velocidad_caminar

	if agachado:
		velocidad_actual = velocidad_agachado

	var objetivo_x := direccion.x * velocidad_actual
	var objetivo_z := direccion.z * velocidad_actual

	velocity.x = move_toward(
		velocity.x,
		objetivo_x,
		aceleracion * delta
	)

	velocity.z = move_toward(
		velocity.z,
		objetivo_z,
		aceleracion * delta
	)

	if not primera_persona and direccion.length_squared() > 0.01:
		var angulo := atan2(-direccion.x, -direccion.z)

		rotation.y = lerp_angle(
			rotation.y,
			angulo,
			minf(velocidad_rotacion * delta, 1.0)
		)

	if is_on_floor():
		if Input.is_action_just_pressed("jump") and not agachado:
			velocity.y = fuerza_salto
	else:
		velocity.y -= gravedad * delta

	move_and_slide()
