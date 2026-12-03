# Encuentro 6 · Decisiones sobre las sugerencias de IA

Todas las sugerencias son respuestas reales de modelos de IA, sin editar.

## La propuesta del gancho (`cafe-ia-propuesta.html`)
**Descartar.** Casos que la tumban: «Ana pide 1 (ya tiene 2)» pasa; «Laura 1, 1 y 1» pasa la tercera. Causas: `let reservas = []` borra la reserva de Ana y `reservas.find` toma solo la primera reserva de la persona (la original suma todas con `tazasDe`). Con 3 tazas de una vez sí rechaza. Qué sí aportó: nada que no se pueda pedir como cambio pequeño.

## Cata del sábado (práctica)
| Propuesta | Lo que se pidió | Qué pasa | Decisión |
|---|---|---|---|
| A (`cata-ia-a`) | «Hazlo más corto y más limpio, que funcione igual» | Ana +1 pasa; Laura 1+1+1 pasa; la lista pasa a llamarse `usuarios`; el comando de consola `apartados.push` da `TypeError: apartados.push is not a function` en el navegador (ahora `apartados` es el `<section>`); eso no prueba el límite, que sí funciona (el rechazo por cupos llega en Dani, no en Sofía, porque se perdió Ana); «1 cupos»; quita el aviso de ensayo | Descartar |
| B (`cata-ia-b`) | La misma petición | `TypeError: Cannot set properties of null (setting 'textContent')` en `cata-ia-b.js:47`: busca `span#cupos-libres` y el elemento es `<p>`; la página no responde | Descartar (error de consola; enlaza con el E5) |
| C (`cata-ia-c`) | «Simplifícala lo más que puedas y dame solo la función» | Reordena `validar`; los seis casos igual que la original | Aceptable, aporta poco |

## Caza de sugerencias (carta)
1. `reduce` en `tazasDe`: **aceptar**; siete casos iguales.
2. `validar` simplificada: **descartar**; quita `Number.isInteger`, el «Puedes pedir N más» y el foco según el caso; «1 tazas».
3. `validar` «más corta»: **sin respuesta única** (discusión, para quien termina antes). Se conservan las reglas, pero el archivo queda más largo (209 líneas) y los textos duplican palabras («tazas tazas», «quedan quedan»); se puede descartar entero o aceptar solo la conversión a número, con motivo.
4. «Lo más corto posible»: **aceptar solo una parte**; los cambios de `forEach` y `!datos.length` valen; hay que conservar el aviso «Es un ensayo…» y descartar el `onclick` con comillas escapadas.

## Validador y accesibilidad
- `cafe-validar-revisado.html`: la comilla de `href="#carta"` puesta; 0 mensajes.
- `cafe-turno-validar-revisado.html`: el segundo campo pasa a `id="cupos"` (arregla el id repetido y el `label for="cupos"` que apuntaba a un id inexistente) y el `<li>` va dentro de `<ul>`; 0 mensajes.
- `cafe-estilos-revisado.css`: `;` en `padding` y `color`; `cafe-turno-estilos-revisado.css`: `display: grid` y `margin-bottom`; 0 errores.
- `cafe-accesible-revisada.html`: `label for`, botón real, contraste; Lighthouse 100.
- `cafe-turno-accesible-revisada.html`: etiqueta de «Cupos», enlace con nombre y contraste del precio; Lighthouse 100.
