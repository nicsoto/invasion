extends "res://integracion/tests/pruebas_niveles.gd"
## Victoria conjunta y tiempos de llegada: pruebas con las escenas del equipo.

func captura(nombre: String) -> void:
	if "--capturas" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/invasion-victoria-" + nombre + ".png")

func _ejecutar() -> void:
	change_scene_to_file(Partida.ruta_nivel(1))
	await esperar_escena(Partida.ruta_nivel(1))
	var nivel = current_scene
	var plataforma = nivel.plataforma_activa()
	nivel.intervalo_enemigos = 9999
	verificar(plataforma.tiempo_restante > 25, "El nivel 1 concede más tiempo que los 25 segundos anteriores")
	print("PREPARACION INICIAL NIVEL 1: ", plataforma.preparacion)
	await captura("inicio")
	# Orientar solo el piloto de prueba; no depender del mouse del escritorio.
	nivel.nave.set_process_unhandled_input(false)
	var destino: Vector3 = nivel.punto_nave.global_position
	nivel.nave.look_at(Vector3(destino.x, nivel.nave.global_position.y, destino.z), Vector3.UP)
	for i in 600:
		if nivel.nave_cerca_del_asteroide():
			break
		Input.action_press("arriba")
		await physics_frame
	Input.action_release("arriba")
	await pasos(3)
	verificar(nivel.nave_cerca_del_asteroide(), "Se llega a la plataforma volando a velocidad normal, sin turbo")
	if not nivel.nave_cerca_del_asteroide():
		push_error("No se pudo completar la ruta de vuelo de prueba")
		quit(1)
		return
	await tecla(KEY_E)
	verificar(nivel.a_pie and nivel.personaje.en_transicion, "El traslado incluye el desembarco animado")
	await pasos(110)
	verificar(not nivel.personaje.en_transicion and plataforma.generados == 0 and plataforma.tiempo_restante >= 15,
		"Tras volar y desembarcar queda margen para orientarse antes del ataque")
	await tecla(KEY_P)
	var tiempo: float = plataforma.tiempo_restante
	await pasos(90)
	verificar(plataforma.tiempo_restante == tiempo, "La pausa detiene el contador de preparación")
	await tecla(KEY_P)
	# No se recupera tiempo por alejarse de la torre.
	nivel.personaje.global_position.x -= 5
	await pasos(20)
	verificar(plataforma.tiempo_restante < tiempo, "Alejarse no reinicia ni extiende la preparación")
	preparar(nivel)
	await eliminar_oleada(nivel, plataforma)
	verificar(nivel.plataformas_pendientes() == 0 and not nivel.terminado,
		"Defender la torre no gana si faltan naves grandes")
	verificar(nivel.naves_restantes() == 2 and nivel.naves_generadas == 0,
		"Las naves que aún no aparecen también cuentan como pendientes")
	nivel._actualizar_hud(0)
	verificar(nivel.estado.text.contains("2 por llegar") and nivel.estado.text.contains("Vuelve a la nave"),
		"El HUD explica qué falta después de defender la torre")
	await captura("defensa-completa")
	nivel._al_completar_plataforma(0)
	verificar(nivel.plataformas_defendidas == 1, "La defensa no se cuenta dos veces")
	nivel.personaje.global_position = nivel.punto_bajada.global_position
	await pasos(3)
	await tecla(KEY_E)
	await pasos(3)
	verificar(not nivel.a_pie and nivel.mira.visible, "Se puede volver a la nave y apuntar para completar el objetivo espacial")
	nivel.crear_enemigo_espacial(nivel.nave)
	nivel.crear_enemigo_espacial(nivel.nave)
	verificar(nivel.naves_generadas == 1 and nivel.enemigos.size() == 1, "Nivel 1 respeta una nave simultánea")
	var enemigo = nivel.enemigos[0]
	var id: int = enemigo.get_instance_id()
	enemigo.set_physics_process(false)
	enemigo.global_position = nivel.nave.global_position + Vector3(0, 20, 45)
	# Salir de la cúpula para comprobar el proyectil espacial real.
	nivel.nave.global_position += Vector3(0, 25, 40)
	await pasos(3)
	enemigo.global_position = nivel.nave.camara.global_position - nivel.nave.camara.global_basis.z * 40
	enemigo.global_position.y = maxf(enemigo.global_position.y, 25)
	await pasos(3)
	nivel.nave.camara.look_at(enemigo.get_node("CollisionShape3D").global_position)
	nivel.nave.disparar()
	await pasos(100)
	verificar(enemigo.salud == 75, "Los disparos de la nave dañan realmente al enemigo grande")
	enemigo.derrotado.emit()
	verificar(nivel.naves_derrotadas == 0, "Una señal prematura no cuenta como baja")
	enemigo.take_damage(1000)
	nivel._al_derrotar_nave(id)
	verificar(nivel.naves_derrotadas == 1 and not nivel.terminado, "Una baja se cuenta una sola vez y no termina la cuota")
	await pasos(3)
	nivel._actualizar_enemigos(9999)
	verificar(nivel.naves_generadas == 2 and nivel.enemigos.size() == 1, "Aparece la segunda nave de la cuota finita")
	nivel.enemigos[0].take_damage(1000)
	verificar(nivel.terminado and Partida.resultado == "victoria", "La última nave completa la victoria tras defender la torre")
	await esperar_escena(Partida.MENU)

	current_scene.jugar_nivel(2)
	await esperar_escena(Partida.ruta_nivel(2))
	nivel = current_scene
	print("PREPARACION INICIAL NIVEL 2: ", nivel.plataforma_activa().preparacion)
	preparar(nivel)
	verificar(nivel.total_enemigos_espaciales == 4 and nivel.max_enemigos_espaciales == 2,
		"Nivel 2 tiene cuatro naves totales y dos simultáneas")
	var segunda = nivel.lista_plataformas[1]
	var cerca: float = nivel.calcular_preparacion(segunda)
	nivel.nave.global_position.x -= 300
	var lejos: float = nivel.calcular_preparacion(segunda)
	verificar(lejos > cerca, "Una ruta más larga concede más tiempo para llegar")
	nivel.a_pie = true
	nivel.personaje.global_position = nivel.nave.global_position + Vector3(70, 0, 0)
	var con_retorno: float = nivel.calcular_preparacion(segunda)
	verificar(con_retorno > lejos, "La preparación incluye volver caminando a la nave")
	nivel.personaje.reproducir_cinematicas = true
	var con_animacion: float = nivel.calcular_preparacion(segunda)
	verificar(con_animacion > con_retorno, "También se reserva tiempo para la animación de desembarco")
	nivel.nave.vel_actual = nivel.nave.vel_sprint
	verificar(nivel.calcular_preparacion(segunda) == con_animacion, "Usar turbo no reduce el tiempo concedido")
	nivel.nave.vel_normal *= 0.5
	verificar(nivel.calcular_preparacion(segunda) > con_animacion, "Una nave más lenta recibe más tiempo de traslado")
	nivel.nave.vel_normal *= 2
	nivel.a_pie = false
	nivel.personaje.reproducir_cinematicas = false
	nivel.nave.global_position = Vector3.ZERO
	await eliminar_naves(nivel)
	for i in 10:
		nivel._actualizar_enemigos(9999)
	verificar(nivel.naves_generadas == 4 and nivel.enemigos.is_empty(), "Agotar la cuota impide reemplazos infinitos")
	verificar(not nivel.terminado, "Destruir todas las naves no gana mientras quedan plataformas")
	await bajar_en(nivel, nivel.plataforma_activa())
	# Terminar lejos del punto de subida para exigir tiempo de retorno.
	nivel.personaje.global_position = nivel.plataforma_activa().to_global(Vector3(-12, 0.2, -8))
	await eliminar_oleada(nivel, nivel.plataforma_activa())
	verificar(nivel.indice_activa == 1 and segunda.preparacion > 28, "La segunda plataforma recibe un plazo mayor que los 28 segundos anteriores")
	print("PREPARACION SEGUNDA PLATAFORMA NIVEL 2: ", segunda.preparacion)
	var plazo: float = segunda.preparacion
	await pasos(60)
	verificar(segunda.tiempo_restante < plazo and segunda.estado == segunda.Estado.PREPARACION,
		"El reloj de la siguiente torre corre durante el traslado")
	nivel.subir()
	await bajar_en(nivel, segunda)
	await eliminar_oleada(nivel, segunda)
	verificar(nivel.terminado and Partida.resultado == "victoria", "También se puede ganar destruyendo primero las naves y después defendiendo las torres")
	await esperar_escena(Partida.MENU)

	current_scene.jugar_nivel(3)
	await esperar_escena(Partida.ruta_nivel(3))
	nivel = current_scene
	print("PREPARACION INICIAL NIVEL 3: ", nivel.plataforma_activa().preparacion)
	preparar(nivel)
	verificar(nivel.total_enemigos_espaciales == 6 and nivel.max_enemigos_espaciales == 3,
		"Nivel 3 tiene seis naves totales y tres simultáneas")
	nivel.crear_enemigo_espacial(nivel.nave)
	nivel.enemigos[0].take_damage(1000)
	await pasos(3)
	await tecla(KEY_P)
	await tecla(KEY_R)
	await pasos(10)
	nivel = current_scene
	preparar(nivel)
	verificar(nivel.naves_generadas == 0 and nivel.naves_derrotadas == 0 and nivel.plataformas_defendidas == 0,
		"Reiniciar borra los contadores y repone la preparación")
	var primera = nivel.plataforma_activa()
	primera.tiempo_restante = 0
	await pasos(3)
	verificar(primera.generados == 1 and not nivel.a_pie, "El ataque empieza al agotarse el tiempo aunque el jugador no haya aterrizado")
	primera.torre.recibir_ataque_pequeno(1000)
	verificar(nivel.terminado and Partida.resultado == "derrota", "Perder la torre sigue causando derrota")
	await esperar_escena(Partida.MENU)
	current_scene.queue_free()
	await pasos(5)
	print("RESULTADO: %d comprobaciones, %d fallos" % [_comprobaciones, _fallos])
	quit(1 if _fallos else 0)
