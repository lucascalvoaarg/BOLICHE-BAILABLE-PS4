
extends CanvasLayer

@onready var panel: ColorRect = $panel
@onready var continuar: Button = $panel/centro/contenedor/Continuar
@onready var ajustes: Button = $panel/centro/contenedor/Ajustes
@onready var menu_principal: Button = $"panel/centro/contenedor/Menu principal"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	panel.hide()

	for boton in [continuar, ajustes, menu_principal]:
		if boton != null:
			boton.focus_mode = Control.FOCUS_ALL

	continuar.pressed.connect(reanudar_juego)
	ajustes.pressed.connect(mostrar_ajustes)
	menu_principal.pressed.connect(ir_menu_principal)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game") and not event.is_echo():
		get_viewport().set_input_as_handled()
		alternar_pausa()


func alternar_pausa() -> void:
	var pausar := not get_tree().paused

	get_tree().paused = pausar
	panel.visible = pausar

	if pausar:
		continuar.grab_focus()


func reanudar_juego() -> void:
	get_tree().paused = false
	panel.hide()


func mostrar_ajustes() -> void:
	print("Los ajustes todavía no están implementados.")


func ir_menu_principal() -> void:
	get_tree().paused = false

	get_tree().change_scene_to_file("res://MenuPrincipal.tscn")
