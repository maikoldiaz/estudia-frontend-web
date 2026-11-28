# Encuentro 5 · Depurar con evidencia

**Pregunta del día:** tu página falla. ¿Cómo sabes por qué antes de cambiar el código?

## Cómo abrir las páginas

- **Sin instalar nada:** desde el enlace de GitHub Pages del curso. Sirve para mirar y comprobar con DevTools.
- **En tu computador (opcional, se prepara antes de la clase):** en la página principal del repositorio (la raíz), **Code → Download ZIP**; extrae y abre en VS Code la carpeta `encuentros/05-depurar-con-evidencia`. Con Live Server (extensión de VS Code: Extensions → «Live Server»): clic derecho sobre el `.html` → **Open with Live Server**. Sin él, en la terminal de esa carpeta: `python -m http.server 8000` (o `npx serve`) y abre `http://localhost:8000`. Así Red muestra el **404** de una ruta rota. Si abres el archivo con doble clic (`file://`), las fichas 2 y 3 funcionan igual; en la 1 Red muestra `(failed)` o `ERR_FILE_NOT_FOUND`: es el mismo problema con otro texto.
- **Temporal o guardado:** lo que cambias en Estilos o en Elementos de DevTools sirve para comprobar una hipótesis y desaparece al recargar. El cambio que cuenta es el que guardas en el archivo (`Ctrl + S`) y luego recargas (F5).

| Archivo | Qué es |
|---|---|
| [`cafe-sintaxis.html`](cafe-sintaxis.html) | Carta con la lista vacía. Abre la consola |
| [`cafe-presentacion.html`](cafe-presentacion.html) | Carta que no responde: haz una reserva |
| [`cafe-ruta.html`](cafe-ruta.html) | Carta sin foto |
| [`cafe-logica.html`](cafe-logica.html) | Carta que cuenta mal: reserva 2 tazas a nombre de Laura y mira el contador |
| [`cafe-reservas.html`](cafe-reservas.html) | La carta que funciona, para comparar |
| [`cafe-turno-consola.html`](cafe-turno-consola.html) | Tu turno · Consola: otra carta con la lista vacía |
| [`cafe-turno-elementos.html`](cafe-turno-elementos.html) | Tu turno · Elementos: otra carta, los precios no se ven |
| [`cafe-turno-red.html`](cafe-turno-red.html) | Tu turno · Red: otra carta, algo falta junto al título |
| [`cafe-turno-sources.html`](cafe-turno-sources.html) | Tu turno · Sources: otra carta, Camila no puede reservar 2 tazas |
| [`granos-muestra.html`](granos-muestra.html) | Muestra breve para empezar: una página y un mensaje rojo |
| [`granos-ruta.html`](granos-ruta.html), [`granos-filtro.html`](granos-filtro.html), [`granos-agotado.html`](granos-agotado.html) | Práctica: fichas 1, 2 y 3 |
| [`granos.html`](granos.html) | La tienda que funciona, para comparar |
| [`mi-app/BITACORA.md`](mi-app/BITACORA.md) | Plantilla de bitácora para tu proyecto |
| [`mi-app/bitacora-ejemplo.md`](mi-app/bitacora-ejemplo.md) | Una bitácora ya escrita, de ejemplo |

## Tu turno: el gemelo de cada error

Recarga (F5) antes de empezar cada uno. Cada gemelo es la misma carta del café con otra causa.

1. **Consola · `cafe-turno-consola.html`.** Abre la página: ¿aparece la carta? `F12` → Consola. Copia el mensaje rojo con su archivo y línea. Clic en el enlace del archivo y copia la línea que se marca: ¿qué símbolo falta?
2. **Elementos · `cafe-turno-elementos.html`.** ¿Ves el precio de cada preparación? `Ctrl + Shift + C` y clic en el espacio vacío entre la descripción y el botón. En Estilos, desmarca la propiedad que lo esconde: ¿aparece?
3. **Red · `cafe-turno-red.html`.** Mira el título: ¿qué hay junto a «Café La Ladera»? Red → recarga (F5) → fila en rojo: copia nombre y estado. Abre esa misma dirección cambiando la extensión por `.svg`.
4. **Sources · `cafe-turno-sources.html`.** Reserva Camila, V60, 2 tazas y compara con lo esperado. En Fuentes (Sources) abre `cafe-turno-sources.js` y haz clic en el número de línea 125. Repite la reserva: la página se pausa. En Scope lee `yaTiene` y `tazas`; en la consola escribe la condición de la línea 125, tal cual, y mira si da `true` o `false`. Continúa con `F8`.

Si te sobra tiempo, con tu copia: en `cafe-turno-sources.js`, para «estar seguro», cambia dos cosas a la vez: lo que crees que es la causa y el máximo por persona de la constante del principio (de 2 a 3). ¿Cuál era la causa? Deshaz los cambios uno por uno y prueba con otro caso: Mateo, 3 tazas.

## Cada tipo de error, su panel

Primero escríbela tú: en una línea, el panel de cada tipo (sintaxis, ruta, lógica y presentación). Después abre la tabla para comparar.

<details>
<summary>Ya la escribí: ver la tabla</summary>

| Tipo | Cómo se nota | Dónde se ve | Qué panel lo prueba |
|---|---|---|---|
| **Sintaxis** | El script no corre | Mensaje rojo con archivo y línea | **Consola** |
| **Ruta de recurso** | Falta una imagen, un CSS o un script | Solicitud con 404 | **Red** |
| **Lógica** | Corre, pero el resultado es otro; sin mensaje rojo | Valores mientras corre | **Sources**: breakpoint y Scope |
| **Presentación** | El texto existe y no se ve | El elemento y sus estilos | **Elementos** → Estilos |

</details>

Abrir DevTools: `F12`. Consola: `Ctrl + Shift + J`. Seleccionar un elemento: `Ctrl + Shift + C`. En Firefox, «Sources» se llama «Depurador».

## Un reporte que se puede repetir

«La reserva no funciona» no se puede investigar. Escríbelo así:

```
Hago ______ con la entrada ______.
Espero ______.
Veo ______.
```

## Práctica: la tienda de café en grano

Trabajen en parejas: **manos** usa la página y DevTools, **ojos** dicta y pregunta «¿qué prueba eso?», uno de los dos escribe la ficha. Cada ficha tiene cinco pasos:

1. **Reproducir:** la entrada y el paso. «Hago ___ con ___.»
2. **Observar:** esperado y observado, con el texto exacto, en el panel que corresponde.
3. **Proponer una causa:** «Creo que ___ porque ___». Una sola.
4. **Cambiar UNA condición:** solo una, y anótala.
5. **Repetir:** vuelve a la entrada del paso 1. ¿Cambió lo observado?

No borren mensajes de la consola antes de saber de dónde vienen.

| Ficha | Página | Reproducir | Esperado | Observado | Panel y evidencia | Causa | Una condición cambiada | ¿Se repite? |
|---|---|---|---|---|---|---|---|---|
| 1 | `granos-ruta.html` | | | | | | | |
| 2 | `granos-filtro.html` | | | | | | | |
| 3 | `granos-agotado.html` | | | | | | | |

**Apoyo:** abre `granos-muestra.html`. No aparece ninguna tarjeta. ¿Qué dice el mensaje rojo, en qué archivo y línea? ¿Qué hay en esa línea?

**Variación:** en la ficha 2, con un breakpoint dentro de la función del filtro, explica por qué el valor de `tuesteElegido` no cambia aunque cambies el tueste. Después pon un breakpoint condicional que solo pare cuando `selector.value` sea `"Oscuro"`.

## Tu página: bitácora de un error

Trabajas sobre tu carpeta `mi-proyecto`. Copia [`mi-app/BITACORA.md`](mi-app/BITACORA.md) junto a tu `index.html`.

1. **Reproducir:** elige un error real de tu página o una tarjeta de abajo. Escribe cómo repetirlo con una entrada y un paso, lo esperado y lo observado.
2. **Localizar:** abre el panel de la tabla que corresponde. Escribe una hipótesis y la evidencia (texto copiado o captura). Todavía no cambies el código.
3. **Cambiar una condición y confirmar:** cambia solo una cosa. Repite la entrada del paso 1 y anota el caso que confirma la corrección. Guarda también la versión que funciona.

Si la causa todavía no está comprobada, escríbelo en la bitácora: es una respuesta válida.

**Tarjetas «rompe tu página».** Antes, copia tu `app.js` como `app-copia.js`. Elige una, predice lo que dirá DevTools y compruébalo.

- **Llave o paréntesis:** quita un `}` o un `)` de cierre en tu `app.js`. ¿Qué dice la consola y en qué línea?
- **Ruta:** cambia el `src` de una imagen, el `href` de tu CSS o el `src` de tu script por una carpeta que no existe. ¿Qué dice Red?
- **Número como texto:** quita un `Number(...)` donde leas un número de un campo. ¿Qué valor muestra el panel Scope?
- **El límite:** cambia un `<` por `<=` en una condición de tu página. ¿Con qué entrada se nota?

**Niveles.** Apoyo: un error de consola o de ruta con la ficha guiada. Base: un error de lógica o de presentación con una hipótesis comprobada en Sources o en Elementos. Reto: un breakpoint condicional (clic derecho sobre el número de línea), un *logpoint* en lugar de un `console.log`, o en Red «Disable cache» y una conexión «Slow 4G».

## La prueba del compañero

El **autor** comparte pantalla. El **revisor** abre la bitácora y dicta; el autor solo obedece:

1. «Vuelve a la versión con el error.» ¿Se reproduce siguiendo solo los pasos escritos?
2. «Muéstrame la evidencia.» ¿Está en el panel que dijo la bitácora?
3. «Aplica el cambio y repite la entrada.» ¿Pasa lo que dice el caso que confirma?

El revisor cuenta lo que pudo repetir y lo que no. Después, el autor elige **una** observación, hace un ajuste y escribe qué cambió. Si la causa todavía no está comprobada, lo reconoce y acuerdan qué revisar después.

## Solución de referencia

En [`solucion/`](solucion/) está cada página de la práctica ya corregida. Cada una cambia **una sola condición**, la que señala la evidencia:

- [`granos-ruta-revisada.html`](solucion/granos-ruta-revisada.html): el CSS se pedía en `estilos/granos.css`, una carpeta que no existe (Red: 404). Ahora apunta a `granos.css`.
- [`granos-filtro-revisado.html`](solucion/granos-filtro-revisado.html): `tuesteElegido` se leía una sola vez, al cargar la página. Ahora se lee dentro de la función, en cada cambio del selector (Sources: con un breakpoint se ve el valor viejo).
- [`granos-agotado-revisado.html`](solucion/granos-agotado-revisado.html): las tarjetas agotadas desaparecían por una regla `display: none` de `granos-agotado.css` (Elementos → Estilos). La página revisada ya no carga esa hoja.
- [`granos-muestra-revisada.html`](solucion/granos-muestra-revisada.html): la consola decía `conteos is not defined`. La variable se llama `conteo`.

Compara cada una con tu ficha: ¿tu causa es la misma? ¿Cambiaste una sola cosa? Si llegaste a otra corrección que también funciona, escribe en tu ficha por qué funciona.
