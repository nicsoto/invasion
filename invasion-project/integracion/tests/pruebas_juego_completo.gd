extends SceneTree
## Verifica la UI real y el recorrido completo entre ambos combates.

var fallos := 0
var comprobaciones := 0

func _initialize():
	call_deferred("ejecutar")

func verificar(valor: bool, descripcion: String):
	comprobaciones += 1
	if not valor:
		fallos += 1
		push_error(descripcion)
	else:
		print("OK: ", descripcion)

func pasos(cantidad: int):
	for i in cantidad:
		await physics_frame

func tecla(codigo: Key):
	var evento := InputEventKey.new()
	evento.physical_keycode = codigo
	evento.pressed = true
	root.push_input(evento, true)
	await process_frame
	evento = evento.duplicate()
	evento.pressed = false
	root.push_input(evento, true)
	await process_frame

func pulsar(boton: Button):
	var punto := boton.get_global_rect().get_center()
	var movimiento := InputEventMouseMotion.new()
	movimiento.position = punto
	root.push_input(movimiento, true)
	for presionado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.position = punto
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = presionado
		root.push_input(evento, true)
		await process_frame
	await pasos(3)

func captura(nombre: String):
	if "--capturas" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/invasion-conjunto-" + nombre + ".png")

func ejecutar():
	change_scene_to_file("res://menu.tscn")
	await pasos(5)
	var menu = current_scene
	await captura("menu")
	verificar(menu.get_node("Menu principal").visible and not menu.get_node("victoria menu").visible,
		"La portada muestra solo sus paneles y oculta la victoria")
	await pulsar(menu.get_node("Menu principal/VBoxContainer/boton niveles"))
	verificar(menu.get_node("niveles menú").visible, "Clic real abre la selección de nivel")
	await pulsar(menu.get_node("niveles menú/VBoxContainer/boton nivel1"))
	verificar(current_scene.scene_file_path.ends_with("nivel_1.tscn"), "Nivel 1 abre la integración del equipo")
	var nivel = current_scene
	var nave = nivel.nave
	verificar(root.get_camera_3d() == nave.camara_exterior, "El vuelo comienza en tercera persona")
	await tecla(KEY_C)
	verificar(root.get_camera_3d() == nave.camara_cabina, "C cambia a la vista del piloto")
	await tecla(KEY_ESCAPE)
	await tecla(KEY_C)
	verificar(paused and not nivel.get_node("HUD").visible and nave.camara_cabina.current,
		"La pausa oculta el HUD y bloquea el cambio de cámara")
	await pulsar(nivel.menu_pausa.get_node("pausamenu/VBoxContainer/Button"))
	verificar(paused and nivel.menu_pausa.get_node("niveles menú").visible, "Niveles sigue disponible en pausa")
	await pulsar(nivel.menu_pausa.get_node("back"))
	await pulsar(nivel.menu_pausa.get_node("pausamenu/VBoxContainer/Continuar"))
	verificar(not paused and current_scene == nivel and nivel.get_node("HUD").visible and nave.camara_cabina.current,
		"Continuar con el mouse devuelve la misma partida y cámara")
	nivel.personaje.reproducir_cinematicas = false
	nave.global_position = nivel.punto_nave.global_position
	await tecla(KEY_E)
	await tecla(KEY_C)
	verificar(nivel.a_pie and nivel.personaje.camara.current, "C no cambia la vista a pie")
	await tecla(KEY_E)
	verificar(not nivel.a_pie and nave.camara_cabina.current, "Al volver a subir se conserva la primera persona")
	await tecla(KEY_C)
	verificar(nave.camara_exterior.current, "C vuelve a la cámara exterior")
	change_scene_to_file("res://integracion/prueba_completa.tscn")
	await pasos(5)
	var juego = current_scene
	verificar(juego.defensa.estado == juego.defensa.Estado.ESPERA,
		"La torre espera mientras se combate en el espacio")
	juego.nave.global_position = juego.punto_nave.global_position
	await tecla(KEY_E)
	verificar(not juego.a_pie, "La primera fase conserva el objetivo espacial")
	juego.nave.global_position = Vector3.ZERO
	await tecla(KEY_P)
	var espera: float = juego.espera_enemigo
	await pasos(10)
	verificar(paused and juego.interfaz.get_node("pausamenu").visible and juego.espera_enemigo == espera,
		"La UI pausa la simulación y muestra sus controles")
	await pulsar(juego.interfaz.get_node("pausamenu/VBoxContainer/Button2"))
	verificar(paused and juego.interfaz.get_node("controles").visible, "Controles mantiene la partida pausada")
	await pulsar(juego.interfaz.get_node("back"))
	await pulsar(juego.interfaz.get_node("pausamenu/VBoxContainer/Continuar"))
	verificar(not paused and not juego.interfaz.visible, "Continuar recupera el control del juego")
	juego.espera_enemigo = 0
	await pasos(3)
	var enemigo = juego.enemigo_actual
	await captura("espacio")
	enemigo.set_physics_process(false)
	enemigo.global_position = Vector3(0, 0, -20)
	await pasos(3)
	# Apuntar con la cámara: el cañón está desplazado respecto de la mira.
	juego.nave.camara.look_at(enemigo.get_node("CollisionShape3D").global_position)
	juego.nave.disparar()
	await pasos(45)
	verificar(enemigo.salud == 75, "El disparo real de la nave daña al enemigo espacial")
	# Disparo enemigo real: origen y dirección controlados para validar daño al jugador.
	enemigo.canon.global_position = juego.nave.global_position + Vector3(0, 1, -12)
	enemigo.canon.look_at(juego.nave.get_node("CollisionShape3D").global_position)
	enemigo.disparar()
	await pasos(35)
	verificar(juego.nave.salud == 75, "El proyectil enemigo alcanza y daña a la nave")
	for i in juego.cantidad_naves:
		if i > 0:
			juego.espera_enemigo = 0
			await pasos(3)
			enemigo = juego.enemigo_actual
		enemigo.take_damage(100)
		await pasos(3)
	verificar(juego.fase == juego.Fase.ATERRIZAJE and juego.naves_derrotadas == 3,
		"Solo derrotar las tres naves completa el objetivo espacial")
	await pasos(5)
	verificar(not is_instance_valid(juego.enemigo_actual), "El generador deja de crear naves al completar la fase")
	juego.personaje.reproducir_cinematicas = false
	juego.nave.global_position = juego.punto_nave.global_position
	juego.defensa.preparacion = 0
	juego.defensa.intervalo_llegadas = 0.2
	await tecla(KEY_E)
	verificar(juego.a_pie and juego.fase == juego.Fase.DEFENSA,
		"E desembarca e inicia la defensa tras despejar el espacio")
	await pasos(65)
	await captura("terrestre")
	verificar(juego.defensa.generados == 4, "La oleada terrestre genera exactamente cuatro atacantes")
	for atacante in juego.defensa.get_node("Atacantes").get_children():
		atacante.recibir_disparo_desde(100, juego.personaje)
	await pasos(3)
	verificar(juego.terminado and paused and juego.interfaz.get_node("VICTORIA").visible,
		"Completar ambos combates muestra la nueva pantalla de victoria")
	await captura("victoria")
	await tecla(KEY_P)
	verificar(paused, "La victoria no permite reanudar una partida terminada")
	await pulsar(juego.interfaz.get_node("victoria menu/VBoxContainer/Button2"))
	verificar(current_scene.scene_file_path.ends_with("menu.tscn") and not paused,
		"Volver al menú libera la partida y la pausa")
	change_scene_to_file("res://integracion/prueba_completa.tscn")
	await pasos(5)
	juego = current_scene
	juego.defensa.torre.recibir_ataque_pequeno(180)
	await pasos(2)
	verificar(paused and juego.interfaz.get_node("DERROTA").visible,
		"La torre destruida muestra la nueva pantalla de derrota")
	await pulsar(juego.interfaz.get_node("derrota menu/VBoxContainer/Button"))
	juego = current_scene
	verificar(not paused and not juego.terminado and juego.naves_derrotadas == 0 and juego.defensa.torre.salud == 180,
		"Reintentar reinicia la torre y ambos objetivos")
	juego.nave.salud = 0
	await pasos(3)
	verificar(paused and juego.interfaz.get_node("DERROTA").visible,
		"Perder la nave también muestra derrota")
	paused = false
	current_scene.queue_free()
	await pasos(3)
	print("RESULTADO: %d comprobaciones, %d fallos" % [comprobaciones, fallos])
	quit(1 if fallos else 0)
