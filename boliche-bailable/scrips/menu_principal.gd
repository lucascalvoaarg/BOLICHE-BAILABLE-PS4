
extends Control

const RUTA_ESCENARIO = "res://Escenario.tscn"

func _ready() -> void:
	var jugar: Button = get_node_or_null("centro/contenedor/jugar")
	var partida_nueva: Button = get_node_or_null("centro/contenedor/Partida Nueva")

	# Conectar los dos botones a Nueva Partida
	for boton in [jugar, partida_nueva]:
		if boton != null:
			boton.focus_mode = Control.FOCUS_ALL

			if not boton.pressed.is_connected(iniciar_partida):
				boton.pressed.connect(iniciar_partida)

	# Seleccionar Nueva Partida al iniciar
	if partida_nueva != null:
		partida_nueva.call_deferred("grab_focus")
	elif jugar != null:
		jugar.call_deferred("grab_focus")


func iniciar_partida() -> void:
	if not ResourceLoader.exists(RUTA_ESCENARIO):
		push_error("No encuentro Escenario.tscn. Revisá su ubicación.")
		return

	var resultado := get_tree().change_scene_to_file(RUTA_ESCENARIO)

	if resultado != OK:
		push_error("Error al cargar el escenario: " + str(resultado))
