# Bitácora de depuración · Café La Ladera

## Caso 1 · El contador de tazas suma mal

**Reproducción** (una entrada y un paso)
Hago clic en «Reservar» con el nombre Laura, V60 y 2 tazas, con la página recién cargada.

**Esperado:** «Llevamos 4 de 50 tazas con reserva para hoy.» (Ana tiene 2 y Laura 2)

**Observado:** «Llevamos 22 de 50 tazas con reserva para hoy.» La consola no muestra ningún error. Después, Mateo pide 1 taza y sale «No se anotó: hoy solo quedan 28 tazas con reserva».

**Hipótesis** (una sola causa)
Creo que las tazas de Laura se guardan como texto y la suma junta los números en vez de sumarlos, porque «22» es un 2 pegado a otro 2.

**Evidencia** (el panel que lo prueba y lo que viste)
- Panel: Sources, breakpoint en la línea `const problema = validar(nombre, tazas);` y panel Scope.
- Lo que vi: `tazas: "2"` (con comillas) y, en la consola, `typeof tazas` → `'string'`. Eso muestra que el valor entra como texto; todavía no muestra que cause el 22.
- Para seguir el valor hasta la suma: recargué, desactivé ese breakpoint y puse otro en la línea `total += r.tazas;` con la condición `r.nombre === "Laura"`. Reservé Laura, V60, 2 una sola vez.
- Lo que vi en esa pausa: `r.tazas: "2"` y `total: 2`. Después de F10 (siguiente línea): `total: "22"`. El 2 de Ana y el "2" de Laura se pegaron como texto.

**Estado de la causa:** [x] comprobada · [ ] aún no comprobada

**Cambio** (una sola condición)
- Antes: el valor del campo se guardaba tal como lo entrega el formulario (texto).
- Después: convertí el valor a número antes de guardarlo y de sumarlo.

**Después de guardar el cambio** recargué la página (F5) antes de repetir la entrada, para empezar sin reservas viejas.

**Caso que confirma la corrección**
- Entrada: Laura, V60, 2 tazas; luego Mateo, Siphon, 1 taza; luego Camila, Kyoto drip, 2 tazas.
- Esperado: «Llevamos 4», «Llevamos 5» y «Llevamos 7 de 50 tazas».
- Observado: «Llevamos 4 de 50», «Llevamos 5 de 50» y «Llevamos 7 de 50».

**Lo que sigue sin comprobar:** el caso de las 50 tazas del día; no lo probé.
