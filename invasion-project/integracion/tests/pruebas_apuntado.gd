extends SceneTree
## Apuntado con zoom (clic derecho) del personaje a pie.
## Ejecutar: godot --headless --path invasion-project --script res://integracion/tests/pruebas_apuntado.gd

const Partida = preload("res://integracion/partida.gd")

var _fallos := 0
var _comprobaciones := 0

func _initialize() -> void:
	_ejecutar.call_deferred()

func verificar(condicion: bool, descripcion: String) -> void:
	_comprobaciones += 1
	if condicion:
		print("OK: " + descripcion)
	else:
		_fallos += 1
		push_error("FALLO: " + descripcion)

func pasos(cantidad: int) -> void:
	for i in range(cantidad):
		await physics_frame
		await process_frame

func clic_derecho(presionado: bool) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_RIGHT
	evento.pressed = presionado
	Input.parse_input_event(evento)
	await process_frame

func mover_mouse(personaje, dx: float) -> float:
	var antes: float = personaje.rotation.y
	var evento := InputEventMouseMotion.new()
	evento.relative = Vector2(dx, 0)
	personaje._unhandled_input(evento)
	return absf(personaje.rotation.y - antes)

func _ejecutar() -> void:
	change_scene_to_file(Partida.ruta_nivel(1))
	for i in range(30):
		await process_frame
	var nivel = current_scene
	nivel.intervalo_enemigos = 9999.0
	var pj = nivel.personaje
	pj.reproducir_cinematicas = false
	var plataforma = nivel.plataforma_activa()
	plataforma.tiempo_restante = 9999.0
	nivel.nave.global_position = plataforma.get_node("PuntoNave").global_position + Vector3(0, 6, 8)
	await pasos(3)
	nivel.bajar()
	await pasos(40)

	var eventos := InputMap.action_get_events("pie_apuntar")
	var es_clic_derecho: bool = eventos.size() > 0 and eventos[0] is InputEventMouseButton \
		and eventos[0].button_index == MOUSE_BUTTON_RIGHT
	verificar(es_clic_derecho, "La acción pie_apuntar existe y usa el clic derecho")
	var fov_normal: float = pj.camara.fov
	var arma_normal: Vector3 = pj.arma.position
	verificar(not pj.apuntando and is_equal_approx(fov_normal, 78.0), "Sin apuntar, la cámara mantiene el FOV normal (78)")
	var giro_normal: float = mover_mouse(pj, 100)

	var cambios: Array = []
	pj.apuntado_cambiado.connect(func(valor): cambios.append(valor))
	await clic_derecho(true)
	await pasos(20)
	verificar(pj.apuntando and cambios == [true], "Mantener clic derecho activa el apuntado y avisa con la señal")
	verificar(absf(pj.camara.fov - pj.fov_apuntado) < 0.5, "Al apuntar, la cámara hace zoom (FOV %.1f)" % pj.camara.fov)
	verificar(absf(pj.arma.position.x) < absf(arma_normal.x) - 0.2, "Al apuntar, el arma se mueve al centro de la pantalla")
	verificar(pj.get_node("CapaApuntado/Vineta").visible, "Al apuntar se oscurecen los bordes de la pantalla")
	verificar(nivel.mira.scale.x < 0.8, "Al apuntar, la mira del nivel se achica")
	var giro_apuntando: float = mover_mouse(pj, 100)
	verificar(giro_apuntando < giro_normal * 0.6, "Al apuntar, el mouse gira más lento para afinar la puntería")

	Input.action_press("pie_adelante")
	Input.action_press("pie_correr")
	await pasos(40)
	var rapidez: float = Vector2(pj.velocity.x, pj.velocity.z).length()
	Input.action_release("pie_correr")
	Input.action_release("pie_adelante")
	verificar(rapidez <= pj.velocidad_apuntado + 0.01, "Apuntando no se puede correr (%.1f m/s)" % rapidez)
	pj.velocity = Vector3.ZERO
	await pasos(10)

	# Un blanco justo al centro de la mira: el disparo con zoom debe acertarle.
	var blanco := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = SphereShape3D.new()
	forma.shape.radius = 0.4
	blanco.add_child(forma)
	var codigo := GDScript.new()
	codigo.source_code = "extends StaticBody3D\nvar golpes := 0\nfunc recibir_disparo_terrestre(_d):\n\tgolpes += 1\n\treturn true\n"
	codigo.reload()
	blanco.set_script(codigo)
	nivel.add_child(blanco)
	blanco.global_position = pj.camara.global_position - pj.camara.global_basis.z * 5.0
	await pasos(3)
	var acierto: Array = []
	pj.disparo_realizado.connect(func(valor): acierto.append(valor), CONNECT_ONE_SHOT)
	pj._recarga = 0.0
	var disparo: bool = pj.disparar()
	verificar(disparo and acierto == [true] and blanco.golpes == 1, "Disparar apuntando acierta al blanco del centro de la mira")
	verificar(pj.canon.global_position.distance_to(pj.arma.global_position) < 0.6, "El trazo del disparo sale del arma también al apuntar")
	blanco.queue_free()

	await clic_derecho(false)
	await pasos(20)
	verificar(not pj.apuntando and is_equal_approx(pj.camara.fov, fov_normal), "Al soltar el clic derecho vuelve el FOV normal")
	verificar(pj.arma.position.distance_to(arma_normal) < 0.01, "Al soltar, el arma vuelve a su posición")
	verificar(not pj.get_node("CapaApuntado/Vineta").visible and nivel.mira.scale.x > 0.99, "Al soltar, la vista y la mira vuelven a la normalidad")

	# Subir a la nave con el zoom puesto no debe dejarlo pegado.
	await clic_derecho(true)
	await pasos(20)
	nivel.subir()
	await pasos(5)
	verificar(not pj.apuntando and is_equal_approx(pj.camara.fov, fov_normal) and not pj.get_node("CapaApuntado/Vineta").visible,
		"Subir a la nave mientras se apunta quita el zoom")
	verificar(nivel.nave.camara.current, "En la nave el clic derecho no cambia nada (sigue la cámara de la nave)")
	await clic_derecho(false)
	nivel.bajar()
	await pasos(20)
	verificar(not pj.apuntando and is_equal_approx(pj.camara.fov, fov_normal), "Al volver a bajar, el personaje parte sin zoom")

	Input.action_release("pie_apuntar")
	print("RESULTADO: %d comprobaciones, %d fallos" % [_comprobaciones, _fallos])
	quit(1 if _fallos else 0)
