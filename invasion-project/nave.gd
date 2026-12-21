extends CharacterBody3D

var bala_escena = preload("res://bala.tscn")
var esta_activa = true
var can_shoot = true
var salud = 100


var vel_normal = 20.0
var vel_sprint = 45.0
var vel_actual = 20.0

# Sprint
var tiempo_ultimo_w = 0.0
var esta_sprinteando = false

var sensibilidad = 0.004

@onready var menu_muerte = $HUD/MenuMuerte

@onready var head = $Head
@onready var canon = $Head/Canon
@onready var camara_exterior: Camera3D = $Head/Camera3D
@onready var camara_cabina: Camera3D = $Head/CamaraCabina
@onready var camara: Camera3D = camara_exterior

@onready var sonido_disparo: AudioStreamPlayer3D = $SonidoDisparoNaveJugador

#muerte
@onready var camara_muerte: Camera3D = $CamaraMuerte
@onready var modelo_nave: Node3D = $chata
@onready var _pose_exterior := modelo_nave.transform
@onready var _pose_desde_cabina: Transform3D = head.transform.affine_inverse() * _pose_exterior

var explosion_escena = preload("res://explosion.tscn")
var esta_muerto := false

@onready var barra_salud = $HUD/BarraSalud
@onready var menu_pausa = $HUD/MenuPausa
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	if event.is_action_pressed("Pausa"):
		var esta_pausado = not get_tree().paused
		get_tree().paused = esta_pausado
		menu_pausa.visible = esta_pausado
		
		if esta_pausado:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else: 
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if get_tree().paused:
		return
	if not esta_activa:
		return

	if event.is_action_pressed("cambiar_camara"):
		camara = camara_cabina if camara == camara_exterior else camara_exterior
		_actualizar_modelo()
		camara.make_current()
		get_viewport().set_input_as_handled()

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * sensibilidad)
		head.rotate_x(-event.relative.y * sensibilidad)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-60), deg_to_rad(60))
		_actualizar_modelo()

	# Sprint
	if event.is_action_pressed("arriba"):
		var tiempo_actual = Time.get_ticks_msec() / 1000.0
		if tiempo_actual - tiempo_ultimo_w < 0.3:
			esta_sprinteando = true
		tiempo_ultimo_w = tiempo_actual
		
	if event.is_action_released("arriba"):
		esta_sprinteando = false

func _actualizar_modelo() -> void:
	# En cabina la proa acompaña la mira, incluso al apuntar hacia abajo.
	if esta_activa and camara == camara_cabina:
		modelo_nave.transform = head.transform * _pose_desde_cabina
	else:
		modelo_nave.transform = _pose_exterior

func _physics_process(delta):
	if esta_muerto:
		move_and_slide()
		return

	if get_tree().paused: return
	if not esta_activa: return

	vel_actual = vel_sprint if esta_sprinteando else vel_normal

	
	var input_dir = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * vel_actual
		velocity.z = direction.z * vel_actual
	else:
		velocity.x = move_toward(velocity.x, 0, vel_actual)
		velocity.z = move_toward(velocity.z, 0, vel_actual)
		
	var vertical = 0.0
	if Input.is_action_pressed("ascender"): vertical += 1.0
	if Input.is_action_pressed("descender"): vertical -= 1.0
	velocity.y = vertical * vel_actual

	move_and_slide()

	# Disparo
	if Input.is_action_pressed("disparar") and can_shoot:
		disparar()

func disparar():
	can_shoot = false
	
	if sonido_disparo:
		sonido_disparo.play()
		
	var nueva_bala = bala_escena.instantiate()
	nueva_bala.disparador = "jugador" 
	get_parent().add_child(nueva_bala)
	nueva_bala.global_transform = canon.global_transform 
	# La cámara está desplazada respecto del cañón: converger en la mira.
	var desde: Vector3 = camara.global_position
	var destino: Vector3 = desde - camara.global_basis.z * 250.0
	var consulta := PhysicsRayQueryParameters3D.create(desde, destino, collision_mask, [get_rid()])
	var impacto := get_world_3d().direct_space_state.intersect_ray(consulta)
	if not impacto.is_empty():
		destino = impacto.position
	if nueva_bala.global_position.distance_squared_to(destino) > 0.01:
		nueva_bala.look_at(destino)
	
	await get_tree().create_timer(0.2).timeout
	can_shoot = true
	
func take_damage(cantidad):
	if not esta_activa or esta_muerto:
		return
	if salud <= 0:
		return
		
	salud -= cantidad
	barra_salud.value = salud
	
	if salud <= 0:
		iniciar_cinematica_muerte_nave()

func iniciar_cinematica_muerte_nave() -> void:
	esta_muerto = true
	esta_activa = false
	
	_actualizar_modelo()
	camara_muerte.make_current()
	
	velocity = Vector3(0.5, 0.2, 0)
	
	await get_tree().create_timer(0.5).timeout
	
	var nueva_explosion = explosion_escena.instantiate()
	get_tree().current_scene.add_child(nueva_explosion)
	nueva_explosion.global_position = global_position
	
	modelo_nave.hide()
	
	await get_tree().create_timer(1.5).timeout
	mostrar_menu_muerte()
	
func mostrar_menu_muerte():
	get_tree().paused = true
	menu_muerte.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func set_activa(valor: bool):
	esta_activa = valor
	_actualizar_modelo()
	velocity = Vector3.ZERO
	esta_sprinteando = false
	barra_salud.visible = valor
	if valor:
		add_to_group("jugador")
		camara.make_current()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		remove_from_group("jugador")
		camara.current = false
		
	
	


func _on_boton_jugar_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_boton_salir_pressed() -> void:
	get_tree().quit()
