# Encuentro 6 · Validar y revisar con criterio

**Pregunta del día:** tu página funciona. ¿Cómo revisas su calidad y qué haces con lo que sugiere una IA?

## Cómo abrir las páginas

- **Sin instalar nada:** desde el enlace de GitHub Pages del curso.
- **En tu computador (opcional):** en la página principal del repositorio (la raíz), **Code → Download ZIP**; extrae y abre en VS Code la carpeta `encuentros/06-validar-y-revisar`. Con Live Server (clic derecho sobre el `.html` → **Open with Live Server**) o, en la terminal de esa carpeta, `python -m http.server 8000`.
- Al validar o pedirle ayuda a una IA, usa solo trozos de tu código: **nunca claves, contraseñas ni datos de personas reales**.

| Archivo | Qué es |
|---|---|
| [`cafe-validar.html`](cafe-validar.html) | Carta que se ve bien. Pega su código en el validador de HTML |
| [`cafe-turno-validar.html`](cafe-turno-validar.html) | Tu turno: otra carta. ¿Cuántas causas hay? |
| [`cafe-estilos.css`](cafe-estilos.css) | Hoja de estilos para el validador de CSS |
| [`cafe-turno-estilos.css`](cafe-turno-estilos.css) | Tu turno: otra hoja de estilos |
| [`cafe-accesible.html`](cafe-accesible.html) | Página válida: ¿es accesible? Lighthouse y Tab |
| [`cafe-turno-accesible.html`](cafe-turno-accesible.html) | Tu turno: otra página válida |
| [`cafe-reservas.html`](cafe-reservas.html) | La carta que funciona, para comparar |
| [`cafe-ia-propuesta.html`](cafe-ia-propuesta.html), [`ia/diff-gancho.txt`](ia/diff-gancho.txt) | Una propuesta de IA para dejar la carta «más corta», y lo que cambia |
| [`cafe-ia-pequeno.html`](cafe-ia-pequeno.html), [`ia/diff-pequeno.txt`](ia/diff-pequeno.txt) | Un cambio pequeño pedido a una IA |
| [`cata-sabado.html`](cata-sabado.html) | La cata del sábado (original) |
| [`cata-ia-a.html`](cata-ia-a.html), [`cata-ia-b.html`](cata-ia-b.html), [`cata-ia-c.html`](cata-ia-c.html) | Tres propuestas de IA para la cata, con sus [`ia/cata-a.diff`](ia/cata-a.diff), [`ia/cata-b.diff`](ia/cata-b.diff), [`ia/cata-c.diff`](ia/cata-c.diff) |
| [`ia/caza-1.diff`](ia/caza-1.diff) … [`ia/caza-4.diff`](ia/caza-4.diff) | Caza de sugerencias: ¿aceptar, descartar o aceptar una parte? |
| [`lighthouse-turno-accesible.html`](lighthouse-turno-accesible.html) | Reporte de Lighthouse ya preparado |
| [`mi-app/REVISION.md`](mi-app/REVISION.md) | Plantilla de revisión para tu proyecto |
| [`mi-app/revision-ejemplo.md`](mi-app/revision-ejemplo.md) | Una revisión ya escrita, de ejemplo |

## Tu turno

1. **Validador de HTML** ([validator.w3.org/nu](https://validator.w3.org/nu/), «Check by direct input»). Abre `cafe-turno-validar.html`, `Ctrl + U`, copia todo y pégalo. ¿Cuántos mensajes? ¿Cuántas **causas** distintas? Corrige solo la primera y valida otra vez.
2. **Validador de CSS** ([jigsaw.w3.org/css-validator](https://jigsaw.w3.org/css-validator/), «By direct input»). Pega `cafe-turno-estilos.css`. Para cada error: ¿el nombre no existe o el valor no corresponde?
3. **Válido no es lo mismo que accesible.** Abre el reporte de Lighthouse ya preparado ([`lighthouse-turno-accesible.html`](lighthouse-turno-accesible.html)) de `cafe-turno-accesible.html`. Elige **un** hallazgo y localiza el elemento; después pulsa `Tab` en la página: ¿hasta dónde llega el foco? (Si te sobra tiempo, ejecuta Lighthouse tú: DevTools → Lighthouse → solo *Accessibility*.)
4. **Marca el diff.** Abre `ia/diff-gancho.txt`: en rojo lo que sale, en verde lo que entra. ¿Qué líneas cambian lo que hace la página?

## Pedirle algo a una IA

1. **Muestra** solo el trozo que necesitas, sin claves ni datos reales.
2. Pide **un cambio pequeño**.
3. Pide **la explicación** de cada línea.
4. **Prueba** el caso que querías corregir y uno que ya funcionaba.

**Regla:** si no puedes explicar una línea, no entra.

## Tabla de casos de la carta

Corre estos casos en la versión original y en la propuesta, con el mismo orden. Recarga (F5) antes de cada fila.

| Caso | Qué haces | Debe pasar |
|---|---|---|
| 1 taza | Laura, V60, 1 | Se anota |
| 3 tazas | Laura, V60, 3 | No se anota: «1 o 2 tazas» |
| Sin nombre | Nombre vacío, V60, 1 | No se anota |
| Quien ya tiene 2 | Ana, Kyoto drip, 1 | No se anota |
| Una por una | Laura, V60, 1; otra vez 1; otra vez 1 | La tercera no se anota |
| Prensa francesa | Filtro «Sin reserva» | Solo la prensa francesa, sin botón |
| El día lleno | En la consola: `reservas.push({ nombre: "Grupo", metodo: "V60", tazas: 48 }); pintarReservas();`. Anota «Quedan… de 50»; luego Laura, V60, 1 y anota otra vez | Con Ana (2) y el grupo (48): «Quedan 0 de 50» y no se anota |
| Capacidad agotada | Recarga y, solo en la propuesta, `tazas: 50` en el mismo comando; luego Laura, V60, 1 | «Quedan 0 de 50» y no se anota |

## Práctica: tres propuestas para la cata

Parejas: **manos** usa la página, **ojos** dicta y pregunta «¿puedes explicar esa línea?», uno de los dos escribe. Corran en `cata-sabado.html` y en las propuestas A, B y C estos casos: 1 cupo · 3 cupos · sin nombre · Ana, 1 · Laura 1, 1 y 1 · llenar los cupos por la página (Laura 2, Camila 2, Mateo 2, Sofía 2, Dani 1: ¿en quién se rechaza?). Para cada propuesta: aceptar o descartar, con el motivo.

## Tu página: revisión de calidad

Trabajas sobre tu carpeta `mi-proyecto`. Copia [`mi-app/REVISION.md`](mi-app/REVISION.md) junto a tu `index.html`.

1. **Validar y agrupar:** valida tu HTML y tu CSS, y agrupa los mensajes por causa. Atiende primero la estructural.
2. **Corregir una causa y comprobar:** cambia solo eso, valida de nuevo y repite tu recorrido principal (el caso corregido y uno que ya funcionaba).
3. **Pedir un cambio pequeño:** pídele a una IA un solo cambio, explica cada línea, corre tus casos antes y después, acepta o descarta.
4. **Registrar:** completa `REVISION.md` con hallazgos, sugerencias aceptadas o descartadas con su motivo y tus casos.

**Niveles.** Apoyo: un hallazgo del validador de HTML, una sugerencia breve comparada con el original (la 1 de la caza), el caso corregido y uno que ya funcionaba, y la decisión explicada en una frase. Base: un hallazgo estructural, una sugerencia explicada y tres casos. Reto: además, un hallazgo de Lighthouse comprobado con `Tab` y el prompt con el que lo conseguiste.

## La prueba del compañero

El **autor** comparte pantalla y controla el teclado; el **revisor** abre tu `REVISION.md` y **dicta** los casos de la sección 4; el autor los ejecuta sin explicar. El revisor cuenta lo que se pudo repetir y lo que no, y qué no comprueba el validador. El autor precisa el caso que no se pudo repetir.

## Para el próximo encuentro

Guarda `REVISION.md` y la versión que funciona de tu página. Instala **Git** en tu computador (Windows: *Git for Windows* con Git Bash; macOS: escribe `git --version` en la Terminal) y comprueba que `git --version` responde.

## Solución de referencia

En [`solucion/`](solucion/) está cada página de la práctica ya revisada:

- [`cafe-validar-revisado.html`](solucion/cafe-validar-revisado.html): faltaba la comilla de cierre en `href="#carta"`; 0 mensajes en el validador.
- [`cafe-turno-validar-revisado.html`](solucion/cafe-turno-validar-revisado.html): el segundo campo pasa a `id="cupos"` (arregla el id repetido y el `label for="cupos"` que no apuntaba a nada) y el `<li>` va dentro de un `<ul>`; 0 mensajes.
- [`cafe-estilos-revisado.css`](solucion/cafe-estilos-revisado.css) y [`cafe-turno-estilos-revisado.css`](solucion/cafe-turno-estilos-revisado.css): los `;` que faltaban, `display: grid` y `margin-bottom`; 0 errores.
- [`cafe-accesible-revisada.html`](solucion/cafe-accesible-revisada.html): `label for`, un botón de verdad y contraste suficiente; Lighthouse 100.
- [`cafe-turno-accesible-revisada.html`](solucion/cafe-turno-accesible-revisada.html): etiqueta para «Cupos», enlace con nombre y contraste del precio; Lighthouse 100.
- [`decisiones-de-ia.md`](solucion/decisiones-de-ia.md): qué se acepta y qué se descarta de cada propuesta de IA (el gancho, la cata A, B y C, y la caza 1 a 4), con el caso que lo demuestra.

Compara con tu `REVISION.md`: ¿llegaste a la misma decisión? Si decidiste distinto, ¿qué caso lo respalda?
