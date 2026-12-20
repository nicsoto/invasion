extends "res://integracion/juego.gd"
## Nivel jugable: une la nave, el personaje, las plataformas de defensa y los enemigos espaciales.
## Se gana al defender todas las plataformas y destruir todas las naves grandes.

const Partida = preload("res://integracion/partida.gd")
const EnemigoGrande = preload("res://enemigo_grande.tscn")
const SonidoVictoria = preload("res://Sonido/you win_victory-midi-by-kleber-kgf.mp3")
const SonidoDerrota = preload("res://Sonido/you lose adamweeden.wav")
## Modelo nuevo de la base (Antonia). Reemplaza la roca antigua de cada plataforma.
const ModeloBase = preload("res://basee.tscn")
## Centro del anillo dentro de basee.tscn, para centrarlo en la plataforma.
const CENTRO_ANILLO := Vector3(2.31, 0, -0.56)

@export var numero := 1
@export var max_enemigos_espaciales := 1
@export_range(1, 30) var total_enemigos_espaciales := 2
@export var intervalo_enemigos := 20.0
@export var distancia_aparicion := 90.0
@export var espera_resultado := 3.0
@export var escala_base := 8.0
## Margen para orientarse y combatir durante el traslado, sin exigir turbo.
@export_range(0.0, 60.0) var margen_preparacion := 20.0
@export_range(1.0, 3.0) var factor_recorrido := 1.5

var terminado := false
var indice_activa := 0
var enemigos: Array = []
var naves_generadas := 0
var naves_derrotadas := 0
var plataformas_defendidas := 0
var _naves_activas: Dictionary = {}
var _tiempo_enemigo := 0.0
var _impacto := 0.0
var _aviso_escudo := 0.0
var _aviso_blindaje := 0.0
var _aviso_torre := 0.0
var _aviso_siguiente := 0.0
var _golpe_piloto := 0.0
var _salud_piloto_anterior := 100
var _salud_torre_anterior := 0

@onready var lista_plataformas: Array = $Plataformas.get_children()
@onready var titulo: Label = $HUD/Panel/Margen/Columna/Titulo
@onready var objetivo: Label = $HUD/Panel/Margen/Columna/Objetivo
@onready var estado: Label = $HUD/Panel/Margen/Columna/Estado
@onready var texto_torre: Label = $HUD/Panel/Margen/Columna/Torre
@onready var barra_torre: ProgressBar = $HUD/Panel/Margen/Columna/BarraTorre
@onready var texto_piloto: Label = $HUD/Piloto
@onready var velo: ColorRect = $HUD/Velo
@onready var resultado: Label = $HUD/Resultado
@onready var golpe: ColorRect = $HUD/Golpe
@onready var sonido_torre: AudioStreamPlayer = $SonidoTorre
@onready var sonido_resultado: AudioStreamPlayer = $SonidoResultado


func _ready():
	for plataforma in lista_plataformas:
		plataforma.add_to_group("plataforma_aterrizaje")
		vestir_plataforma(plataforma)
	super._ready()
	Partida.nivel_actual = numero
	Partida.resultado = ""
	process_mode = Node.PROCESS_MODE_ALWAYS
	for hijo in get_children():
		hijo.process_mode = Node.PROCESS_MODE_PAUSABLE
	sonido_resultado.process_mode = Node.PROCESS_MODE_ALWAYS
	nave.get_node("HUD").hide()
	_salud_piloto_anterior = personaje.salud
	personaje.disparo_realizado.connect(func(acerto):
		if acerto:
			_impacto = 0.14)
	for i in lista_plataformas.size():
		var plataforma = lista_plataformas[i]
		plataforma.defensa_completada.connect(_al_completar_plataforma.bind(i))
		plataforma.torre_destruida.connect(_al_perder_torre)
		plataforma.torre.salud_cambiada.connect(_al_cambiar_torre.bind(i))
		plataforma.cupula.disparo_bloqueado.connect(func(): _aviso_escudo = 1.5)
	titulo.text = "INVASION  /  NIVEL %d" % numero
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	activar_plataforma(0)
	_actualizar_hud(0)

func vestir_plataforma(plataforma: Node3D):
	for ruta in ["Asteroide/Mesh", "RocasInferiores"]:
		var viejo = plataforma.get_node_or_null(ruta)
		if viejo:
			viejo.hide()
#func vestir_plataforma(plataforma: Node3D):
	# Solo cambia la apariencia: la colisión del suelo, la torre y la cúpula no se tocan.
	#for ruta in ["Asteroide/Mesh", "RocasInferiores"]:
		#var viejo = plataforma.get_node_or_null(ruta)
		#if viejo:
			#viejo.hide()
	# Piso metálico donde antes estaba la cara superior de la roca (mismo radio que la colisión).
	#var piso := MeshInstance3D.new()
	#piso.name = "PisoBase"
	#var malla := CylinderMesh.new()
	#malla.top_radius = 18.0
	#malla.bottom_radius = 17.0
	#malla.height = 0.6
	#malla.radial_segments = 64
	#piso.mesh = malla
	#var material := StandardMaterial3D.new()
	#material.albedo_color = Color(0.2, 0.25, 0.24)
	#material.metallic = 0.7
	#material.roughness = 0.45
	#piso.material_override = material
	#piso.position.y = -0.3
	#plataforma.add_child(piso)
	# El anillo queda justo bajo el piso y la aguja central cuelga hacia abajo, lejos de la torre.
	#var base := ModeloBase.instantiate()
	#base.name = "ModeloBase"
	#base.scale = Vector3.ONE * escala_base
	#base.position = Vector3(-CENTRO_ANILLO.x * escala_base, 0.9, -CENTRO_ANILLO.z * escala_base)
	#plataforma.add_child(base)
	#for nombre in ["Mesh", "Mesh2", "Mesh5"]:
		#var aguja = base.get_node_or_null("basee/" + nombre)
		#if aguja:
			#aguja.position.y -= 1.21

func plataforma_activa() -> Node3D:
	return lista_plataformas[indice_activa]

func activar_plataforma(indice: int):
	indice_activa = indice
	var plataforma = plataforma_activa()
	_salud_torre_anterior = plataforma.torre.salud
	_actualizar_barra_torre(plataforma.torre.salud, plataforma.torre.salud_maxima)
	# Se fija una sola vez por plataforma; alejarse no reinicia el contador.
	plataforma.preparacion = calcular_preparacion(plataforma)
	plataforma.iniciar()

func calcular_preparacion(plataforma: Node3D) -> float:
	var distancia_vuelo := maxf(0, distancia_a_plataforma(plataforma) - distancia_para_bajar)
	var viaje := distancia_vuelo / maxf(nave.vel_normal, 1.0)
	if a_pie:
		var distancia_retorno := maxf(0, personaje.global_position.distance_to(nave.global_position) - distancia_para_subir)
		viaje += distancia_retorno / maxf(personaje.velocidad, 1.0)
	var desembarco := 0.0
	if personaje.reproducir_cinematicas and personaje.animador.has_animation("Animation"):
		desembarco = personaje.animador.get_animation("Animation").length / maxf(absf(personaje.animador.speed_scale), 0.1)
	return ceilf(maxf(plataforma.preparacion, viaje * factor_recorrido + desembarco + margen_preparacion))

func _input(event: InputEvent) -> void:
	if terminado or event is not InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_P or event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		alternar_pausa()
	elif event.physical_keycode == KEY_R and get_tree().paused:
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		get_tree().reload_current_scene()
	elif event.physical_keycode == KEY_M and get_tree().paused:
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		Partida.resultado = ""
		get_tree().change_scene_to_file(Partida.MENU)

func alternar_pausa():
	get_tree().paused = not get_tree().paused
	velo.visible = get_tree().paused
	resultado.text = "PAUSA\n\nP: continuar  ·  R: reiniciar nivel  ·  M: volver al menú" if get_tree().paused else ""
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if get_tree().paused else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	if terminado or get_tree().paused:
		return
	super._unhandled_input(event)

func _process(delta):
	if terminado:
		return
	if nave.salud <= 0:
		_terminar(false, "NAVE DESTRUIDA", 2.0)
		return
	if get_tree().paused:
		return
	super._process(delta)
	_actualizar_enemigos(delta)
	_actualizar_balizas()
	_actualizar_hud(delta)

func _actualizar_enemigos(delta):
	if terminado or get_tree().paused:
		return
	enemigos = enemigos.filter(func(enemigo): return is_instance_valid(enemigo))
	var blanco = get_tree().get_first_node_in_group("jugador")
	if blanco == null:
		return
	for enemigo in enemigos:
		enemigo.jugador = blanco
	_tiempo_enemigo += delta
	if _tiempo_enemigo >= intervalo_enemigos and enemigos.size() < max_enemigos_espaciales \
			and naves_generadas < total_enemigos_espaciales:
		_tiempo_enemigo = 0.0
		crear_enemigo_espacial(blanco)

func crear_enemigo_espacial(blanco: Node3D):
	if terminado or get_tree().paused or not is_instance_valid(blanco) \
			or naves_generadas >= total_enemigos_espaciales \
			or enemigos.size() >= max_enemigos_espaciales:
		return
	var angulo = randf_range(0, TAU)
	var desvio = Vector3(cos(angulo), 0, sin(angulo)) * distancia_aparicion
	desvio.y = randf_range(5.0, 20.0)
	var enemigo = EnemigoGrande.instantiate()
	var id: int = enemigo.get_instance_id()
	_naves_activas[id] = enemigo
	enemigo.derrotado.connect(_al_derrotar_nave.bind(id))
	enemigo.disparo_terrestre_bloqueado.connect(_al_bloquear_disparo_terrestre)
	naves_generadas += 1
	add_child(enemigo)
	enemigo.aparecer_en(blanco.global_position + desvio)
	enemigo.jugador = blanco
	enemigos.append(enemigo)

func naves_restantes() -> int:
	# También cuentan los refuerzos que todavía no han aparecido.
	return maxi(0, total_enemigos_espaciales - naves_derrotadas)

func _al_bloquear_disparo_terrestre() -> void:
	_aviso_blindaje = 2.0

func plataformas_pendientes() -> int:
	return maxi(0, lista_plataformas.size() - plataformas_defendidas)

func _al_derrotar_nave(id: int) -> void:
	if terminado or not _naves_activas.has(id):
		return
	if _naves_activas[id].salud > 0:
		return
	enemigos.erase(_naves_activas[id])
	_naves_activas.erase(id)
	naves_derrotadas += 1
	_actualizar_hud(0)
	_comprobar_victoria()

func _comprobar_victoria() -> void:
	if terminado or plataformas_pendientes() > 0 or naves_restantes() > 0:
		return
	if nave.salud <= 0 or personaje.esta_muerto or personaje.salud <= 0:
		return
	for plataforma in lista_plataformas:
		if plataforma.torre.salud <= 0:
			return
	_terminar(true, "NIVEL %d SUPERADO\nPlataformas defendidas y naves grandes destruidas" % numero)

func _actualizar_balizas():
	for i in lista_plataformas.size():
		var marca: Label3D = lista_plataformas[i].get_node("Baliza")
		if i < plataformas_defendidas:
			marca.visible = true
			marca.modulate = Color(0.6, 0.7, 0.65, 0.8)
			marca.text = "✔\nPLATAFORMA %d DEFENDIDA" % (i + 1)
		elif i == indice_activa:
			marca.visible = not (a_pie and plataforma_actual == lista_plataformas[i])
			marca.modulate = Color(0.45, 1, 0.025, 1)
			marca.text = "▼\nPLATAFORMA %d · DEFENDER TORRE" % (i + 1)
		else:
			marca.visible = false

func _actualizar_hud(delta):
	var plataforma = plataforma_activa()
	_impacto = maxf(0, _impacto - delta)
	_aviso_escudo = maxf(0, _aviso_escudo - delta)
	_aviso_blindaje = maxf(0, _aviso_blindaje - delta)
	_aviso_torre = maxf(0, _aviso_torre - delta)
	_aviso_siguiente = maxf(0, _aviso_siguiente - delta)
	_golpe_piloto = maxf(0, _golpe_piloto - delta * 2)
	golpe.color.a = _golpe_piloto * 0.25
	salud_pie.hide()
	mira.visible = not a_pie or (not personaje.en_transicion and not personaje.esta_muerto)
	mira.text = "×" if _impacto > 0 else "+"
	mira.modulate = Color(0.55, 1, 0.12) if _impacto > 0 else Color.WHITE
	# Al apuntar con clic derecho la mira se achica para marcar el zoom.
	var zoom := smoothstep(0.0, 1.0, personaje.progreso_apuntado) if a_pie else 0.0
	mira.pivot_offset = mira.size / 2
	mira.scale = Vector2.ONE * lerpf(1.0, 0.65, zoom)
	texto_piloto.text = ("A PIE  ·  SALUD %d" % personaje.salud) if a_pie else ("NAVE  ·  SALUD %d" % nave.salud)
	var en_esta_plataforma = plataforma_actual == plataforma
	texto_torre.visible = plataformas_pendientes() > 0
	barra_torre.visible = plataformas_pendientes() > 0
	if plataformas_pendientes() == 0 and naves_restantes() == 0:
		objetivo.text = "Ambos objetivos completados."
		estado.text = "Todas las plataformas defendidas y el espacio despejado."
	elif plataformas_pendientes() == 0:
		objetivo.text = "Torres defendidas. Elimina las naves grandes restantes para ganar."
		estado.text = "Vuelve a la nave para terminar el combate espacial." if a_pie else "Busca las naves enemigas: todavía no has terminado el nivel."
	elif plataforma.estado == plataforma.Estado.PREPARACION:
		if a_pie and en_esta_plataforma:
			objetivo.text = "Prepárate junto a la torre; los asaltantes están en camino."
		else:
			objetivo.text = "Vuela a la plataforma %d y baja para defender la torre." % (indice_activa + 1)
		estado.text = "PLATAFORMA %d DE %d  ·  ATAQUE EN %d s" % [indice_activa + 1, lista_plataformas.size(), ceili(plataforma.tiempo_restante)]
	else:
		objetivo.text = "Elimina a los asaltantes antes de que destruyan la torre."
		estado.text = "PLATAFORMA %d DE %d  ·  ASALTANTES RESTANTES: %d" % [indice_activa + 1, lista_plataformas.size(), plataforma.restantes()]
	estado.text += "\nPlataformas defendidas: %d/%d · Naves grandes: %d/%d\nNaves restantes: %d (%d por llegar)" % [plataformas_defendidas, lista_plataformas.size(), naves_derrotadas, total_enemigos_espaciales, naves_restantes(), maxi(0, total_enemigos_espaciales - naves_generadas)]
	if personaje.esta_muerto:
		aviso.text = "Piloto derrotado"
	elif personaje.en_transicion:
		aviso.text = "Desembarcando…"
	elif _aviso_blindaje > 0:
		aviso.text = "Nave grande blindada: usa los disparos de tu nave"
	elif _aviso_siguiente > 0:
		aviso.text = "¡Plataforma defendida! Vuela a la siguiente"
	elif _aviso_escudo > 0:
		aviso.text = "Cúpula: dispara a pie desde dentro"
	elif plataformas_pendientes() > 0 and a_pie and en_esta_plataforma and not plataforma.cupula.contiene(personaje.camara.global_position):
		aviso.text = "Entra en la cúpula para dañar a los asaltantes"
	elif _aviso_torre > 0:
		aviso.text = "¡La torre está bajo ataque!"
	elif plataformas_pendientes() == 0:
		if a_pie:
			aviso.text = "E: subir a la nave" if personaje_cerca_de_la_nave() else "Regresa a tu nave: %d m" % personaje.global_position.distance_to(nave.global_position)
		elif not enemigos.is_empty():
			var distancia := INF
			for enemigo in enemigos:
				if is_instance_valid(enemigo):
					distancia = minf(distancia, nave.global_position.distance_to(enemigo.global_position))
			aviso.text = "Nave enemiga más cercana: %d m" % distancia
		else:
			aviso.text = "Refuerzos enemigos en %d s" % maxi(0, ceili(intervalo_enemigos - _tiempo_enemigo))
	elif not a_pie and not nave_cerca_del_asteroide():
		var distancia = distancia_a_plataforma(plataforma)
		aviso.text = "Plataforma %d: %d m" % [indice_activa + 1, distancia]

func _al_cambiar_torre(actual: int, maxima: int, indice: int):
	if indice != indice_activa:
		return
	if actual < _salud_torre_anterior:
		_aviso_torre = 1.5
		sonido_torre.play()
	_salud_torre_anterior = actual
	_actualizar_barra_torre(actual, maxima)

func _actualizar_barra_torre(actual: int, maxima: int):
	barra_torre.max_value = maxima
	barra_torre.value = actual
	texto_torre.text = "TORRE DE LA PLATAFORMA %d  %d / %d" % [indice_activa + 1, actual, maxima]
	texto_torre.modulate = Color(1, 0.45, 0.15) if actual <= maxima * 0.3 else Color.WHITE
	barra_torre.modulate = texto_torre.modulate

func _al_cambiar_salud_pie(actual, maxima):
	super._al_cambiar_salud_pie(actual, maxima)
	if actual < _salud_piloto_anterior:
		_golpe_piloto = 1.0
	_salud_piloto_anterior = actual

func _al_completar_plataforma(indice: int):
	if terminado or indice != indice_activa or indice < plataformas_defendidas:
		return
	if lista_plataformas[indice].estado != lista_plataformas[indice].Estado.COMPLETADA:
		return
	plataformas_defendidas += 1
	if plataformas_pendientes() > 0:
		_aviso_siguiente = 4.0
		activar_plataforma(indice + 1)
	else:
		_aviso_siguiente = 0.0
	_actualizar_balizas()
	_actualizar_hud(0)
	_comprobar_victoria()

func _al_perder_torre():
	_terminar(false, "TORRE DESTRUIDA")

func _al_morir_a_pie():
	_terminar(false, "PILOTO DERROTADO")

func _terminar(gano: bool, mensaje: String, espera_previa := 0.0):
	if terminado:
		return
	terminado = true
	Partida.resultado = "victoria" if gano else "derrota"
	if espera_previa > 0:
		await get_tree().create_timer(espera_previa, true).timeout
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mira.hide()
	aviso.text = ""
	golpe.color.a = 0.0
	velo.show()
	resultado.text = mensaje
	sonido_resultado.stream = SonidoVictoria if gano else SonidoDerrota
	sonido_resultado.play()
	await get_tree().create_timer(espera_resultado, true).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file(Partida.MENU)
