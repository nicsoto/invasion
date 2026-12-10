extends "res://terrestre/defensa/demo_defensa.gd"
## Ensamblaje local para probar los sistemas del equipo en un nivel finito.

enum Fase { ESPACIAL, ATERRIZAJE, DEFENSA }
@export_range(1, 10) var cantidad_naves := 3
const EnemigoEspacial = preload("res://enemigo_grande.tscn")

var fase := Fase.ESPACIAL
var naves_derrotadas := 0
var enemigo_actual: Node3D
var espera_enemigo := 2.0
@onready var interfaz = $Interfaz/Menu

func _ready():
	iniciar_defensa_automaticamente = false
	super._ready()
	$Interfaz.process_mode = Node.PROCESS_MODE_ALWAYS
	$HUD/Controles.text = $HUD/Controles.text.replace("Esc: salir", "Esc: pausa")
	baliza.text = "PLATAFORMA DE DEFENSA"
	# Una mira común permite apuntar también durante el combate espacial.
	_actualizar_objetivo()

func _input(event: InputEvent) -> void:
	# La UI común administra P/Escape; R reinicia desde cualquier fase.
	if event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_R:
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		get_tree().reload_current_scene()

func _process(delta):
	super._process(delta)
	if terminado or get_tree().paused:
		return
	if fase == Fase.ESPACIAL and not is_instance_valid(enemigo_actual):
		espera_enemigo -= delta
		if espera_enemigo <= 0:
			_crear_nave_enemiga()
	if not a_pie:
		mira.show()
	_actualizar_objetivo()

func _crear_nave_enemiga() -> void:
	enemigo_actual = EnemigoEspacial.instantiate()
	add_child(enemigo_actual)
	# Aparece frente a la mirada, sin superponerse al jugador.
	enemigo_actual.global_position = nave.camara.global_position - nave.camara.global_basis.z * 45.0
	enemigo_actual.derrotado.connect(_al_derrotar_nave)

func _al_derrotar_nave() -> void:
	naves_derrotadas += 1
	espera_enemigo = 2.5
	if naves_derrotadas >= cantidad_naves:
		fase = Fase.ATERRIZAJE
	_actualizar_objetivo()

func _actualizar_objetivo() -> void:
	if fase == Fase.ESPACIAL:
		objetivo.text = "Despeja el espacio: destruye las naves enemigas."
		contador.text = "NAVES DESTRUIDAS: %d / %d" % [naves_derrotadas, cantidad_naves]
		aviso.text = "WASD: volar · Espacio/Q: altura · Clic: disparar · P: pausa"
	elif fase == Fase.ATERRIZAJE:
		objetivo.text = "Espacio despejado. Acércate a la plataforma y baja con E."
		contador.text = "SIGUIENTE OBJETIVO: DEFENDER LA TORRE"

func bajar():
	if fase == Fase.ESPACIAL:
		aviso.text = "Destruye las naves antes de aterrizar."
		return
	super.bajar()
	if fase == Fase.ATERRIZAJE:
		fase = Fase.DEFENSA
		defensa.iniciar()

func _terminar(titulo: String, detalle: String) -> void:
	if terminado:
		return
	super._terminar(titulo, detalle)
	velo.hide()
	resultado.hide()
	interfaz.mostrar_resultado(titulo == "PLATAFORMA DEFENDIDA", titulo, detalle)
