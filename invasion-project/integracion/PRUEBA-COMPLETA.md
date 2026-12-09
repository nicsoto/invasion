# Prueba conjunta

La integración principal se ejecuta con **F5** y ofrece los tres niveles del
equipo desde el menú animado. El Nivel 1 tiene una plataforma, el Nivel 2 dos y
el Nivel 3 tres; se gana defendiendo todas las plataformas del nivel.

Este documento describe la prueba local anterior, que se conserva por separado:
abre `integracion/prueba_completa.tscn` y ejecútala con **F6**.

## Recorrido de prueba

1. Destruye tres naves enemigas. Aparecen una a la vez frente a la mirada; el HUD
   indica cuántas has derrotado. La torre espera durante esta fase.
2. Acércate a la plataforma indicada y pulsa **E** para aterrizar y desembarcar.
3. Defiende la torre de cuatro atacantes. Hay 12 segundos de preparación después
   de desembarcar. Debes disparar a pie desde dentro de la cúpula.
4. Eliminar la oleada conservando la torre completa el nivel. Perder la nave,
   el piloto o la torre muestra la pantalla de derrota.

Los números y la secuencia son parámetros para probar la integración, no una
definición final de los niveles del equipo. No hay progresión automática todavía.

## Controles

| Acción | Control |
| --- | --- |
| Moverse | WASD |
| Apuntar / disparar | Mouse / clic izquierdo |
| Subir / bajar en vuelo | Espacio / Q |
| Aterrizar o volver a subir cerca de la nave | E |
| Saltar / correr a pie | Espacio / Shift |
| Pausar / continuar | P o Escape |
| Reiniciar todo el nivel | R |

La pausa permite continuar, consultar controles o regresar al menú. Victoria y
derrota usan los diseños del menú del equipo. El selector del menú abre los tres niveles del equipo; para repetir esta prueba usa R o Reintentar.

## Organización

`prueba_completa.tscn` hereda la demo de defensa y reutiliza sus escenas, HUD,
sonidos y transición. Su controlador coordina las fases y una generación finita
de naves. `menu.gd` combina el fondo animado con el selector de los tres niveles y los resultados, y también sirve como interfaz de esta prueba local.
La demo terrestre aislada y `integracion/juego.tscn` siguen disponibles con F6.

Para verificar el recorrido y las conexiones reales de los botones:

```bash
godot --headless --path invasion-project --script res://integracion/tests/pruebas_juego_completo.gd --log-file /tmp/invasion-prueba-completa.log
```

Ejecuta el comando desde la raíz del repositorio; reemplaza `godot` por la ruta
del ejecutable si no está en el PATH.
