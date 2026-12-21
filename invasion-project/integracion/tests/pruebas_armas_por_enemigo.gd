extends "res://integracion/tests/pruebas_niveles.gd"
## Disparos reales a pie y desde la nave contra el mismo enemigo grande.
var acierto_terrestre := true

func _ejecutar() -> void:
	change_scene_to_file(Partida.ruta_nivel(1))
	await esperar_escena(Partida.ruta_nivel(1))
	var nivel = current_scene
	preparar(nivel)
	nivel.get_node("SpawnerAsteroides").set_process(false)
	# Situar la prueba lejos de la cúpula: el bloqueo debe venir del enemigo.
	nivel.nave.global_position = Vector3(0, 30, 0)
	nivel.nave.set_activa(false)
	nivel.a_pie = true
	nivel.personaje.global_position = Vector3(0, 30, 0)
	nivel.personaje.set_activo(true)
	nivel.personaje.set_physics_process(false)
	nivel.personaje.disparo_realizado.connect(_al_disparar)
	nivel.crear_enemigo_espacial(nivel.personaje)
	var enemigo = nivel.enemigos[0]
	enemigo.global_position = Vector3(0, 30, -20)
	enemigo.set_physics_process(false)
	await pasos(5)
	nivel.personaje.camara.look_at(enemigo.get_node("CollisionShape3D").global_position)
	verificar(nivel.personaje.disparar(), "El personaje dispara realmente hacia la nave grande")
	verificar(enemigo.salud == 100 and not acierto_terrestre, "El disparo a pie no causa daño ni marca un impacto efectivo")
	verificar(nivel.naves_derrotadas == 0, "Un impacto terrestre no cuenta como nave derrotada")
	await pasos(3)
	verificar(nivel.aviso.text.contains("usa los disparos de tu nave"), "El HUD explica qué arma debe usarse")
	verificar(not enemigo.recibir_disparo_terrestre(1000) and enemigo.salud == 100,
		"El arma terrestre no atraviesa el blindaje aunque aumente su daño")

	nivel.personaje.set_activo(false)
	nivel.nave.set_activa(true)
	nivel.a_pie = false
	nivel.nave.camara.look_at(enemigo.get_node("CollisionShape3D").global_position)
	nivel.nave.disparar()
	await pasos(70)
	verificar(enemigo.salud == 75, "La bala real de la nave sí daña al enemigo grande")
	await tecla(KEY_C)
	nivel.nave.camara.look_at(enemigo.get_node("CollisionShape3D").global_position)
	nivel.nave.disparar()
	await pasos(70)
	verificar(nivel.nave.camara_cabina.current and enemigo.salud == 50,
		"En primera persona el disparo también alcanza el blanco de la mira")
	for i in 2:
		nivel.nave.disparar()
		await pasos(70)
	verificar(not is_instance_valid(enemigo) and nivel.naves_derrotadas == 1,
		"Los disparos espaciales destruyen la nave y suman una baja")
	verificar(not nivel.terminado and nivel.naves_restantes() == 1,
		"Se conservan la cuota de naves y los objetivos de victoria")
	current_scene.queue_free()
	await pasos(5)
	print("RESULTADO: %d comprobaciones, %d fallos" % [_comprobaciones, _fallos])
	quit(1 if _fallos else 0)

func _al_disparar(acerto: bool) -> void:
	acierto_terrestre = acerto
