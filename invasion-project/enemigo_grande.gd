extends CharacterBody3D

signal derrotado
signal disparo_terrestre_bloqueado

const MARGEN_APARICION := 8.0 # Espacio para el casco al orientarse hacia el jugador.

var salud = 100
var velocidad = 8.0
var jugador = null
var bala_escena = preload("res://bala.tscn")
var explosion_escena = preload("res://explosion.tscn")
var tiempo_disparo = 0.0 
var can_shoot = true

@onready var canon = $CanonEnemigo
@onready var barra_vida_3d = $BarraVida3D

#sonido
@onready var sonido_disparo: AudioStreamPlayer3D = $SonidoDisparo
@onready var sonido_impacto: AudioStreamPlayer3D = $SonidoImpacto


func _ready():
	jugador = get_tree().get_first_node_in_group("jugador")
	barra_vida_3d.material_override = barra_vida_3d.get_active_material(0).duplicate()

func aparecer_en(punto: Vector3) -> void:
	# Asignar una posición directamente se salta las colisiones de move_and_slide.
	for cupula in get_tree().get_nodes_in_group("cupula_defensa"):
		var distancia: float = cupula.radio + MARGEN_APARICION
		if cupula.habilitada and punto.distance_to(cupula.global_position) < distancia:
			punto.y = cupula.global_position.y + distancia
	global_position = punto

func _physics_process(delta):
	if salud <= 0:
		return
	jugador = get_tree().get_first_node_in_group("jugador")
	if not is_instance_valid(jugador):
		velocity = Vector3.ZERO
		return
		
	look_at(jugador.global_position, Vector3.UP)
	
	if global_position.distance_to(jugador.global_position) > 15.0:
		var direccion = (jugador.global_position - global_position).normalized()
		velocity = direccion * velocidad
	else:
		velocity = Vector3.ZERO
		
	move_and_slide()
	
	tiempo_disparo += delta
	if tiempo_disparo >= 1.5:
		tiempo_disparo = 0.0
		disparar()

func disparar():
	if salud <= 0:
		return
	
	if sonido_disparo:
		sonido_disparo.pitch_scale = randf_range(0.85, 1.15)
		sonido_disparo.play()
		
	
	can_shoot = false
	var nueva_bala = bala_escena.instantiate()
	nueva_bala.disparador = "enemigo"
	
	get_parent().add_child(nueva_bala)
	nueva_bala.global_transform = canon.global_transform 
	nueva_bala.hacer_enemiga()
	
	
	await get_tree().create_timer(0.5).timeout
	can_shoot = true

func recibir_disparo_terrestre(_cantidad: int) -> bool:
	# El arma a pie consulta esta interfaz antes del daño genérico.
	# Las balas de la nave conservan su ruta de daño por take_damage.
	if salud > 0:
		disparo_terrestre_bloqueado.emit()
	return false

func take_damage(cantidad):
	if salud <= 0:
		return
	salud -= cantidad
	
	if sonido_impacto:
		sonido_impacto.pitch_scale = randf_range(0.8, 1.2) # Variación para sonar a chatarra golpeada
		sonido_impacto.play()
	
	barra_vida_3d.scale.x = salud / 100.0
	if salud <= 30:
		barra_vida_3d.get_active_material(0).albedo_color = Color.RED
		
	if salud <= 0:
		var nueva_explosion = explosion_escena.instantiate()
		
		get_tree().current_scene.add_child(nueva_explosion)
		nueva_explosion.global_position = global_position
		
		$MeshInstance3D.hide()
		derrotado.emit()
		queue_free()
