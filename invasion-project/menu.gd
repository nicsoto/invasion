extends Control
## Interfaz compartida: portada, pausa y resultado del nivel de prueba.

signal pausa_cambiada(pausado: bool)

@export var en_partida := false
const Partida = preload("res://integracion/partida.gd")
@onready var fondo_3d: SubViewportContainer = $SubViewportContainer
@onready var menu_principal = $"Menu principal"
@onready var victoria_menu = $"victoria menu"
@onready var derrota_menu = $"derrota menu"
@onready var titulo_cleared = $cleared
@onready var titulo_derrota = $DERROTA
@onready var titulo_victoria = $VICTORIA
@onready var creditosmenu = $creditosmenu
@onready var creditos = $Creditos

var finalizada := false
var fondo: ColorRect
var detalle: Label

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ignorar_decoracion(self)
	fondo_3d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo_3d.stretch = true
	fondo_3d.get_node("SubViewport").own_world_3d = true
	fondo = ColorRect.new()
	fondo.color = Color(0.005, 0.015, 0.008, 0.93)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	move_child(fondo, 0)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detalle = Label.new()
	detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalle.add_theme_font_size_override("font_size", 20)
	detalle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(detalle)
	detalle.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	detalle.offset_top = -82
	detalle.offset_bottom = -12
	if en_partida:
		fondo_3d.process_mode = Node.PROCESS_MODE_DISABLED
		fondo_3d.get_node("SubViewport").render_target_update_mode = SubViewport.UPDATE_DISABLED
		hide()
	else:
		get_tree().paused = false
		if Partida.resultado == "victoria":
			mostrar_victoria()
		elif Partida.resultado == "derrota":
			mostrar_derrota()
		else:
			volver_al_inicio()
		Partida.resultado = ""

func _ignorar_decoracion(nodo: Node) -> void:
	for hijo in nodo.get_children():
		if hijo is TextureRect or hijo is Label:
			hijo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignorar_decoracion(hijo)

func _input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo:
		return
	var codigo = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if codigo == KEY_P or codigo == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if en_partida and not finalizada:
			alternar_pausa()
		elif not en_partida and codigo == KEY_ESCAPE:
			volver_al_inicio()
	elif en_partida and get_tree().paused and not finalizada:
		if codigo == KEY_R:
			get_viewport().set_input_as_handled()
			_on_boton_reintentar_pressed()
		elif codigo == KEY_M:
			get_viewport().set_input_as_handled()
			_on_boton_menu_desde_pausa_pressed()

func _ocultar_paneles() -> void:
	for hijo in get_children():
		if hijo is CanvasItem:
			hijo.hide()
	show()
	fondo.show()
	if not en_partida:
		fondo_3d.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func alternar_pausa() -> void:
	if not en_partida or finalizada:
		return
	if get_tree().paused:
		get_tree().paused = false
		hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		get_tree().paused = true
		_mostrar_pausa()
	pausa_cambiada.emit(get_tree().paused)

func _mostrar_pausa() -> void:
	_ocultar_paneles()
	$pausa.show()
	$pausamenu.show()

func _on_boton_salir_pressed() -> void:
	get_tree().quit()

func _on_boton_controles_pressed() -> void:
	_ocultar_paneles()
	_mostrar_decoracion()
	for nombre in ["controles", "Label", "Label2", "TextureRect4", "back"]:
		get_node(nombre).show()

func _on_boton_niveles_pressed() -> void:
	_ocultar_paneles()
	_mostrar_decoracion()
	$invasion.show()
	$"niveles menú".show()
	$back.show()
	detalle.text = "Para ganar, defiende todas las plataformas y destruye las naves grandes."
	detalle.show()

func _on_boton_back_pressed() -> void:
	if en_partida:
		if finalizada:
			_on_boton_menu_desde_pausa_pressed()
		else:
			_mostrar_pausa()
	else:
		volver_al_inicio()

func _on_boton_nivel1_pressed() -> void:
	jugar_nivel(1)

func _on_boton_nivel2_pressed() -> void:
	jugar_nivel(2)

func _on_boton_nivel3_pressed() -> void:
	jugar_nivel(3)

func jugar_nivel(numero: int) -> void:
	get_tree().paused = false
	Partida.nivel_actual = numero
	Partida.resultado = ""
	get_tree().change_scene_to_file(Partida.ruta_nivel(numero))

func _on_boton_reintentar_pressed() -> void:
	if en_partida:
		get_tree().paused = false
		get_tree().reload_current_scene()
	else:
		jugar_nivel(Partida.nivel_actual)

func mostrar_victoria() -> void:
	mostrar_resultado(true, "NIVEL %d SUPERADO" % Partida.nivel_actual, "Elige otro nivel o vuelve al menú.")

func mostrar_derrota() -> void:
	mostrar_resultado(false, "NIVEL %d" % Partida.nivel_actual, "Reintenta para volver a defender las plataformas.")

func _on_boton_menu_desde_pausa_pressed() -> void:
	get_tree().paused = false
	if en_partida:
		get_tree().change_scene_to_file("res://menu.tscn")
	else:
		volver_al_inicio()

func volver_al_inicio() -> void:
	finalizada = false
	_ocultar_paneles()
	_mostrar_decoracion()
	$"Menu principal".show()
	$invasion.show()
	$Creditos.show()

func mostrar_resultado(victoria: bool, titulo: String, descripcion: String) -> void:
	finalizada = true
	get_tree().paused = en_partida
	_ocultar_paneles()
	var titulo_resultado = "VICTORIA" if victoria else "DERROTA"
	if victoria and not en_partida and not Partida.es_ultimo_nivel(Partida.nivel_actual):
		titulo_resultado = "cleared"
	get_node(titulo_resultado).show()
	get_node("victoria menu" if victoria else "derrota menu").show()
	detalle.text = titulo + " · " + descripcion
	detalle.show()

func _mostrar_decoracion() -> void:
	for nombre in ["TextureRect", "pelota carga", "frametitulo"]:
		get_node(nombre).show()

func _on_creditos_pressed() -> void:
	_ocultar_paneles()
	_mostrar_decoracion()
	$creditosmenu.show()
	$back.show()
