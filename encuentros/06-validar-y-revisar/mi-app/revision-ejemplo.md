# Revisión de mi página · ejemplo: la carta del café

## 1. Lo que dijo el validador

| Validador | Mensajes | Causas distintas | La que atendí primero (línea y por qué) |
|---|---|---|---|
| HTML | 4 errores | 1 | Mensajes en las líneas 16 y 17; la causa está en la línea 16: falta la comilla de cierre de `href="#carta` en el menú (el validador se perdió en la 17). Los otros tres mensajes salían de la misma causa. Con la comilla puesta bajaron a 0. |
| CSS | 2 errores | 2 | `colour` en `.precio` (nombre de propiedad que no existe) y un `;` que faltaba en `.producto`. |

## 2. Lo que dijo Lighthouse (Accesibilidad)

| Hallazgo | Dónde (elemento) | ¿Lo atendí? |
|---|---|---|
| Contraste insuficiente (2,56 : 1) | `<p class="sub">` del encabezado | Sí: cambié el color a `#f3e4cf` |
| Campo sin etiqueta | `<input id="nombre">` | Sí: `<label for="nombre">` |

## 2b. Prueba manual con el teclado (Tab)

| Qué probé | Qué vi | ¿Lo atendí? |
|---|---|---|
| Pulsar Tab desde el nombre | El foco pasa por nombre y tazas y **nunca llega a «Reservar»** (es un `<div class="boton">`; Lighthouse no lo marcó) | Sí: `<button type="submit">` |

## 3. Sugerencias de IA

| Qué le pedí | Qué propuso | Líneas que cambian comportamiento | ¿Acepté o descarté? | Motivo |
|---|---|---|---|---|
| «Cambia solo la función tazasDe para que use reduce en lugar del bucle for. No toques nada más. Dame solo esa función y explícame qué hace cada línea.» | `tazasDe` con `reduce` | Ninguna: suma lo mismo | Acepté | Pude explicar cada línea: `reduce` recorre `reservas`, suma `tazas` solo si el nombre coincide y empieza en 0. Los cinco casos dieron igual que antes. |
| «Hazlo más corto y más limpio. La página tiene que verse igual.» | Archivo completo de 176 líneas | `let reservas = []` (quita la reserva de Ana) y `reservas.find` en lugar de sumar todas las reservas de la persona | Descarté | Con la versión nueva, Ana pide 1 taza y pasa; Laura pide 1, 1 y 1 y pasa. Rompe la regla de 2 tazas por persona. |

## 4. Casos de regresión

| Caso | Esperado | Antes del cambio | Después del cambio |
|---|---|---|---|
| El caso que corregí: menú con la comilla puesta | 0 errores del validador | 4 errores | 0 errores |
| Un caso que ya funcionaba: Laura, V60, 1 taza | «Listo: 1 taza de V60…» | Listo | Listo |
| Otro caso que ya funcionaba: Ana pide 1 taza (ya tiene 2) | «No se anotó: Ana ya tiene 2 tazas…» | No se anotó | No se anotó |

## 5. Lo que sigue sin comprobar

Probé en Chrome; no lo probé en el celular.
