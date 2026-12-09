# Invasion - Devlog 4

Durante estas semanas trabajamos en los avances de Invasion para el Hito 2. En el devlog anterior hablamos de los cambios que queríamos hacer a partir del feedback de la presentación, principalmente agregar niveles y una condición que obligara al jugador a bajarse de la nave. Ahora juntamos el combate espacial con el terrestre y ya se puede jugar una partida con condiciones de victoria y derrota.

Lo primero fue agregar la torre a las plataformas. Los enemigos pequeños la atacan y, si llegan a destruirla, se pierde el nivel. Cada plataforma tiene una cúpula que bloquea los disparos de la nave, por lo que el jugador tiene que bajar y disparar a pie desde dentro para defenderla.

Con esto buscamos que se tenga que usar la mecánica principal del juego, que es cambiar entre combatir en la nave y combatir a pie. Ya se puede volar hasta una plataforma, aterrizar y bajar del vehículo. Al terminar la defensa, podemos volver a subir para movernos a otra plataforma. También agregamos una animación al bajar de la nave.

![](imagenes/02-defensa-de-la-torre.png)

Combate a pie defendiendo la torre de una plataforma.

También creamos tres niveles. El primero tiene una plataforma, el segundo tiene dos y el tercero tiene tres. Las plataformas se defienden una después de otra, y en los niveles siguientes aparecen más enemigos y se reduce el tiempo entre sus apariciones. Las repartimos por el mapa para que el jugador tenga que viajar entre ellas.

Para ganar hay que derrotar a los enemigos que atacan todas las torres del nivel. Se pierde si destruyen una torre, la nave o al personaje. Agregamos pantallas que indican el resultado de la partida y permiten volver al menú o reintentar el nivel en caso de perder.

![](imagenes/01-llegada-a-la-plataforma.png)

Llegada en la nave a una de las plataformas.

En cuanto a la apariencia del juego, agregamos un menú con el personaje animado y asteroides moviéndose en el fondo. Desde ahí se pueden elegir los niveles y revisar los controles. También trabajamos en los modelos y sonidos del juego. Durante la partida se muestra la vida del jugador, la salud de la torre y cuántos enemigos quedan por derrotar.

Por ahora queremos seguir ajustando la dificultad, sobre todo el tiempo que tiene el jugador para llegar a cada plataforma y defenderla. Nos falta revisar el papel del combate espacial, porque actualmente se puede ganar sin destruir las naves grandes. Además, seguiremos trabajando en las animaciones y el sonido, y queremos preparar una versión de prueba para compartir.

Si prueban el juego, nos serviría saber si se entiende cuándo hay que bajar de la nave y si da tiempo a llegar a la siguiente plataforma para defenderla.
