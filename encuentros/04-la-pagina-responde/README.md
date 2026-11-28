# Encuentro 4 · La página responde

**Pregunta del día:** cuando la persona pulsa o escribe, ¿qué debe pasar? ¿Y cómo sabe si salió bien o mal?

| Archivo | Qué es |
|---|---|
| [`cafe-reservas.html`](cafe-reservas.html) | Café La Ladera con filtros, botones «Reservar» y un formulario que responde. Prueba un caso vacío, uno válido y uno repetido |
| [`completa-listener.html`](completa-listener.html) | Tres huecos en el listener de `submit`: complétalos y comprueba que funciona |
| [`ejercicio-submit.html`](ejercicio-submit.html) | Comenta `evento.preventDefault();` y mira qué hace el navegador |
| [`ejercicio-delegacion.html`](ejercicio-delegacion.html) | Agrega la Chemex y mira cuál lista reacciona: un listener por botón o uno en el contenedor |
| [`cafe-repetido.html`](cafe-repetido.html) | La carta que reserva de más: filtra dos veces, reserva una vez y cuenta los listeners en la consola |
| [`cata-apartar.html`](cata-apartar.html) | Práctica: Café La Ladera · aparta una cata del fin de semana |
| [`mi-app/`](mi-app/) | Plantilla para tu página: el formulario (`cambios-index.txt`), el bloque de eventos (`eventos.js`) y el reto de filtros (`filtros.js`) |

## Pruébalo tú mismo

1. **Tres casos** en `cafe-reservas.html`: vacío, válido (Laura, V60, 2 tazas) y repetido (Ana pide 1 más). Antes de cada «Reservar», di qué esperas ver y copia el mensaje que salió.
2. **Completa el listener** en `completa-listener.html`: reemplaza los tres `___`, pulsa «Aplicar mi código» y comprueba el caso vacío y Laura.
3. **Sin preventDefault** en `ejercicio-submit.html`: escribe `//` delante de `evento.preventDefault();`, aplica y mira «Anotados», las cargas y el `?nombre=` de la barra.
4. **La Chemex** en `ejercicio-delegacion.html`: agrégala en las dos columnas y comprueba cuál responde.
5. **La carta que reserva de más** en `cafe-repetido.html`: pulsa «Con reserva», luego «Todas», reserva una vez a nombre de Laura y en la consola (F12) escribe `getEventListeners(formulario).submit.length`. En Firefox: Inspector → botón «event» junto al formulario.
6. **Un mensaje que no engaña:** reescribe «Error: dato inválido» para el caso del nombre vacío: 1) identifica qué pasó, 2) escribe qué hacer, 3) únelos en una frase que diga que no se anotó y pida escribir el nombre. Un buen mensaje dice qué pasó, qué hacer, se entiende sin el color, devuelve el cursor al campo y, sin servidor, nunca dice «enviado».

## Práctica: aparta una cata

Abre `cata-apartar.html`. El caso vacío se prueba primero, todos juntos, con la página recargada (F5); entre casos no recarguen. **Antes de pulsar «Apartar», cada quien dice qué espera ver.**

1. **Vacío (ya probado):** pulsaron «Apartar» sin nombre. Escriban el mensaje que debería salir: qué pasó y qué hacer.
2. **Válido:** aparten «Cafés de Urrao» a nombre de alguien de la sala. Lean el mensaje completo. ¿Es verdad lo que dice?
3. **Repetido:** sin recargar, aparten otra vez la misma cata con otro nombre. ¿Qué debería pasar? ¿Qué pasó?
4. **Mensajes:** para el válido y el repetido, escriban el mensaje que debería salir: qué pasó y qué hacer.

| Caso | Entrada | Esperado | Observado | Mensaje que debería salir |
|---|---|---|---|---|
| Vacío | nombre en blanco | | | |
| Válido | un nombre y una cata disponible | | | |
| Repetido | la misma cata otra vez | | | |

**Reto:** F12 → **Sources** → `cata-apartar.js`. Encuentren la línea que escribe el mensaje del caso válido y la condición que falta para el caso repetido.

## Tu página

Trabajas sobre tu carpeta `mi-proyecto`, con el `app.js` del encuentro 3.

1. **Escuchar:** agrega a tu `index.html` el formulario y el párrafo del mensaje de [`mi-app/cambios-index.txt`](mi-app/cambios-index.txt). Pega [`mi-app/eventos.js`](mi-app/eventos.js) al final de tu `app.js`. Cambia los textos por los de tu página. Prueba el caso válido: ¿aparece la tarjeta nueva?
2. **Validar y responder:** prueba el caso vacío y el repetido. El mensaje dice qué pasó y qué hacer, el cursor vuelve al campo y el mensaje de éxito no dice que algo se envió.
3. **Tres casos:** recarga y prueba los tres desde el principio. Escribe lo que esperabas y lo que pasó en el registro del final de `app.js`.

Si no responde: F12 → Console. Si dice `null`, revisa que tu HTML tenga `id="formulario"`, `id="campo"` e `id="mensaje"`. Si la página parpadea y se borra lo agregado, falta `evento.preventDefault()`.

## Solución de referencia

- [`solucion/cata-apartar-revisada.html`](solucion/cata-apartar-revisada.html): la práctica de las catas resuelta. Valida antes de cambiar nada, revisa que la cata siga disponible y dice con palabras qué pasó y qué hacer en los tres casos. Prueba el vacío, el válido y el repetido, y compara cada mensaje con el que escribiste en tu tabla. En `cata-apartar-revisada.js`, la condición que faltaba está en el paso 6.
- [`solucion/ejemplo-mi-proyecto/`](solucion/ejemplo-mi-proyecto/): la feria de Belén del encuentro 2, ahora con datos en `app.js`, filtros por categoría y un formulario que responde. Ábrela y prueba los tres casos: vacío, válido («Empanadas Doña Marta») y repetido (el mismo nombre en minúsculas). Luego elige «Artesanías» y anota un puesto de comida: ¿qué dice el mensaje? Al final de `app.js` está el registro de pruebas lleno. Sirve como guía, no como respuesta: tu página es tuya.
