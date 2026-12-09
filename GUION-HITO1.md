# Invasion — Guion de presentación del Hito 1

**Curso:** CC5408 — Taller de Diseño de Videojuegos.  
**Equipo:** Trigger Games — Antonia, Benjamín y Nicolás.  
**Duración total:** 7 minutos.  
**Formato:** explicación oral acompañada de la demo, sin PPT.

Los textos entre comillas son para decir en voz alta. Las indicaciones de
**En pantalla** son acciones del equipo, no parte del discurso. Los tiempos
incluyen hablar, jugar y dejar que el público observe. Ensayar con cronómetro
para ajustar las pausas al ritmo de quien presenta.

## Organización y preparación

- **Antonia:** presenta al equipo, explica la idea y muestra el combate espacial.
- **Nicolás:** explica la mecánica innovadora y el combate terrestre.
- **Benjamín:** explica la transición, el regreso a la nave y el cierre. Puede
  manejar la demo durante toda la presentación para evitar cambiar de operador.

Este reparto es opcional: una persona puede narrar todo y otra manejar la demo.
Todos los integrantes deben asistir el día de su presentación y al menos uno
debe asistir a la otra clase de presentaciones, según las instrucciones del curso.

Antes de empezar:

1. Usar el proyecto oficial `repo`, en la rama `integracion`.
2. Abrir `invasion-project/integracion/juego.tscn` en Godot y ejecutar con **F6**.
   **F5 todavía abre la escena espacial anterior.**
3. Comprobar que la demo se vea en el proyector y que el mouse controle el juego.
4. Dejar el juego pausado con **P** mientras se presenta la idea y la mecánica.
5. Ensayar el recorrido: volar hacia el letrero, bajar, moverse y disparar a pie,
   volver a la nave y despegar. La presentación no depende de derrotar a todos
   los enemigos.

### Distribución de los 7 minutos

| Tiempo | Parte | Voz sugerida |
| --- | --- | --- |
| 0:00–0:40 | Presentación del equipo y del proyecto | Antonia |
| 0:40–1:30 | Idea general e historia | Antonia |
| 1:30–2:20 | Mecánica innovadora y por qué importa | Nicolás |
| 2:20–3:15 | Demo: combate espacial | Antonia |
| 3:15–4:00 | Demo: aterrizar y bajar | Benjamín |
| 4:00–5:35 | Demo: combate terrestre | Nicolás |
| 5:35–6:15 | Demo: volver a la nave y despegar | Benjamín |
| 6:15–7:00 | Qué demuestra el prototipo y cierre | Benjamín |

## 0:00–0:40 — Presentación

**En pantalla:** demo pausada, con el asteroide y el letrero de aterrizaje visibles.

**Antonia:**

> “Hola, somos Trigger Games y nuestro equipo está formado por Antonia,
> Benjamín y Nicolás. Nuestro proyecto se llama Invasion y lo estamos
> desarrollando en Godot para el Taller de Diseño de Videojuegos.
>
> Hoy vamos a mostrar un prototipo de la idea principal: combatir desde una
> nave y poder salir de ella para seguir el enfrentamiento a pie sobre un
> asteroide. Durante la presentación vamos a recorrer ese ciclo completo,
> desde el vuelo hasta el regreso a la nave.”

## 0:40–1:30 — Idea general

**En pantalla:** mantener la pausa. Señalar el espacio y el asteroide con el cursor
si ayuda a explicar dónde ocurren ambos modos.

**Antonia:**

> “Invasion es un juego de acción en tres dimensiones que combina combate
> espacial con movimiento, saltos y disparos a pie.
>
> En la historia, controlamos a un alienígena del planeta 0909, cuyo mundo fue
> invadido por los exodials. Su objetivo es llegar a la base enemiga para
> vengar a su planeta y evitar otra invasión.
>
> La propuesta es que ese viaje tenga encuentros que no se resuelvan todos
> de la misma forma. Desde la nave podemos recorrer el espacio y combatir;
> al bajar a un asteroide, podemos movernos entre obstáculos y buscar
> cobertura. Para este hito estamos mostrando un pequeño escenario que
> permite probar esas dos formas de jugar.”

## 1:30–2:20 — Mecánica innovadora

**En pantalla:** seguir en pausa para que la explicación no compita con el combate.

**Nicolás:**

> “Nuestra mecánica principal es alternar entre el combate espacial y el
> combate a pie dentro del mismo escenario.
>
> La innovación que buscamos está en que cambiar de modo sea una decisión
> táctica. La nave sirve para desplazarse por el espacio; a pie podemos
> acercarnos a los obstáculos, saltar y usarlos para protegernos.
>
> En la idea del juego, algunos enemigos pequeños y veloces aprovechan las
> rocas como escudo, por lo que necesitamos buscar otra forma de atacarlos.
> Para probar esa necesidad en esta demo, usamos centinelas cuyo blindaje
> resiste los disparos de la nave y que sí reciben daño del arma terrestre.
>
> Así, el entorno y el tipo de enemigo dan una razón para bajar, combatir
> desde otra posición y después volver a pilotar.”

## 2:20–3:15 — Mostrar el combate espacial

**En pantalla:** quitar la pausa con **P**. Mostrar un desplazamiento corto hacia
adelante, un movimiento lateral y un cambio de altura. Disparar hacia un enemigo
espacial cuando aparezca, sin dedicar este bloque a perseguirlo o derrotarlo.
Terminar acercándose al asteroide señalado. Reservar unos 20 segundos para que
se observe el vuelo y los disparos mientras no se habla.

**Antonia:**

> “Empezamos controlando la nave. Podemos movernos por el espacio, cambiar
> de altura y disparar a los enemigos. La barra muestra la salud de la nave.
>
> Esta parte permite probar el movimiento y el combate espacial, que fue
> mi responsabilidad dentro del equipo.
>
> Ahora vamos a acercarnos al asteroide que tiene el letrero de zona de
> aterrizaje. Ese es el punto donde conectamos el vuelo con la parte terrestre.”

**Guía para el operador:** WASD para desplazarse, mouse para orientar la vista,
espacio para ascender, **Q para descender** y clic izquierdo para disparar.
No es necesario mostrar todos los controles ni el sprint.

## 3:15–4:00 — Aterrizar y bajar

**En pantalla:** acercarse hasta que aparezca **“E: aterrizar y bajar”**. Pulsar
**E una vez** y dejar unos segundos para apreciar el cambio de cámara, de arma
y de indicador de salud. Alejarse un poco de la nave para continuar a pie.

**Benjamín:**

> “Al acercarnos aparece la opción de aterrizar y bajar. En este prototipo
> usamos una zona fija para demostrar la transición.
>
> Al pulsar E, la nave queda estacionada y pasamos a controlar al personaje.
> También cambia la cámara y se muestra su salud.
>
> Mi parte fue conectar los dos sistemas para poder pasar del vuelo al
> movimiento terrestre y volver, dentro de una misma escena.”

## 4:00–5:35 — Mostrar el combate terrestre

**En pantalla:** caminar lateralmente, hacer un salto y pasar detrás de una roca.
Asomarse para apuntar a un centinela y acertar algunos disparos. Mostrar cómo
baja el número de salud sobre el enemigo. Si resulta cómodo, derrotar uno;
no es un requisito para continuar el guion. Usar el resto del bloque para
mostrar cobertura y un desplazamiento corto, sin alejarse demasiado de la nave.

**Nicolás:**

> “Ahora estamos en la parte terrestre. Podemos caminar, correr, saltar
> y disparar desde la superficie del asteroide. Esta fue mi parte del proyecto.
>
> Las rocas funcionan como cobertura: bloquean los disparos y nos permiten
> cambiar de posición antes de volver a atacar.
>
> Estos son los centinelas especiales que mencionamos. Con el arma terrestre
> sí podemos dañarlos, y el número que aparece sobre ellos muestra su salud.
> Además, avisan antes de disparar, lo que nos da tiempo para movernos o
> buscar protección.”

**Dejar unos segundos de juego sin hablar:** ponerse a cubierto y después
asomarse para acertar un disparo. Si se ve el aviso de ataque, señalarlo.

**Nicolás, después de mostrarlo:**

> “Aquí se ve la decisión que queremos desarrollar: elegir dónde combatir
> según el enemigo y aprovechar el escenario de una forma distinta en cada
> modo. Para esta primera versión nos concentramos en que se pueda probar
> ese cambio y entender para qué serviría dentro del juego.”

**Guía para el operador:** WASD para caminar, espacio para saltar, Shift para
correr y clic izquierdo para disparar. No saltar hacia el vacío ni intentar
recorrer todas las plataformas durante este bloque.

## 5:35–6:15 — Volver a la nave

**En pantalla:** regresar a la nave hasta que aparezca **“E: subir a la nave”**.
Pulsar **E una vez**, ascender con espacio y alejarse un poco del asteroide.
Dejar unos segundos para observar el regreso al vuelo.

**Benjamín:**

> “Para completar el recorrido, volvemos a la nave. Al acercarnos aparece
> la opción de subir, y con E recuperamos el control del vuelo.
>
> Podemos despegar y continuar por el espacio. Ese es el ciclo que buscamos
> para Invasion: viajar en la nave, bajar cuando el encuentro lo requiera,
> combatir aprovechando el terreno y volver a la nave para seguir avanzando.”

## 6:15–7:00 — Cierre

**En pantalla:** pausar con **P** para terminar la explicación sin que avance
el combate. La demo ya mostró vuelo, transición, movimiento y disparos a pie,
cobertura y regreso a la nave.

**Benjamín:**

> “Para este Hito 1 ya tenemos una primera versión jugable con movimiento
> y disparos en ambos modos, enemigos, cobertura y la transición de ida y
> vuelta. Eso nos permite mostrar la idea principal con una demo.
>
> Es un prototipo: el escenario es pequeño y todavía quedan por desarrollar
> más encuentros, niveles, animaciones y ajustes del combate.
>
> Nuestro siguiente objetivo es diseñar situaciones donde la decisión de
> quedarse en la nave o bajar tenga cada vez más importancia. Queremos que
> ambos modos se complementen durante el recorrido del jugador.
>
> Eso es Invasion. Muchas gracias.”

## Apoyo para el ensayo

- Llegar al vuelo a los **2:20**, estar a pie alrededor de los **4:00**, empezar
  el regreso a los **5:35** y comenzar el cierre a los **6:15**.
- Si un combate toma más tiempo, continuar el recorrido aunque el enemigo siga
  vivo. Lo esencial es mostrar ambos modos y la transición completa.
- Si el personaje muere, usar el botón de reintentar. Una frase breve puede ser:
  “También tenemos daño y un estado de derrota; vamos a reintentar para mostrar
  el cambio de modo”. Recortar el combate y priorizar bajar y volver a subir.
- En esta demo integrada, **P pausa** y **Escape cierra el juego**. No usar los
  controles de pausa de la escena terrestre independiente.
- Explicar como propuesta futura la historia completa y los encuentros más
  complejos. No presentar el aterrizaje libre, las animaciones del personaje o
  una pantalla automática de victoria como funciones de esta demo.
