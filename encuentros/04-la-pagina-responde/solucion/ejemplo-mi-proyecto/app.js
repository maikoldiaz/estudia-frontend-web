// ===== 1. Datos: lo que cambia en la página =====
// Los mismos tres puestos que estaban escritos a mano en el index.html del encuentro 2.
// Todos tienen las mismas propiedades. precio es null cuando todavía no se sabe.
let puestos = [
  { nombre: "Arepas La Tía Gloria", categoria: "Comida", descripcion: "Arepas de chócolo y de queso hechas en el puesto.", precio: 4000 },
  { nombre: "Tejidos Manos de Belén", categoria: "Artesanías", descripcion: "Mochilas y bufandas tejidas a mano.", precio: 25000 },
  { nombre: "Huerta El Rodeo", categoria: "Plantas", descripcion: "Plántulas de hortalizas, aromáticas y abono de lombriz.", precio: 3000 },
];

// El filtro que está elegido ahora. Se guarda para que, al agregar un puesto,
// la lista se vuelva a pintar con el mismo filtro que marca el botón.
let filtroActual = "todas";

// ===== 2. Dónde se muestran =====
const contenedor = document.querySelector("#lista");
const filtros = document.querySelector("#filtros");
const formulario = document.querySelector("#formulario");
const campo = document.querySelector("#campo");
const campoCategoria = document.querySelector("#categoria");
const mensaje = document.querySelector("#mensaje");

// ===== 3. Cómo se ve un puesto =====
const crearTarjeta = ({ nombre, categoria, descripcion, precio }) => {
  const tarjeta = document.createElement("article");
  tarjeta.className = "tarjeta";

  const titulo = document.createElement("h3");
  titulo.textContent = nombre;

  const texto = document.createElement("p");
  texto.textContent = `${categoria} · ${descripcion}`;

  const dato = document.createElement("p");
  dato.className = "precio";
  // Con null no hay número que mostrar: se dice con palabras, no con "$null".
  dato.textContent = precio === null ? "Precio por confirmar" : `Desde $${precio.toLocaleString("es-CO")}`;

  tarjeta.append(titulo, texto, dato);
  return tarjeta;
};

// ===== 4. Pintar la lista, o un aviso si está vacía =====
const pintar = (lista) => {
  contenedor.replaceChildren();
  if (lista.length === 0) {
    const aviso = document.createElement("p");
    aviso.className = "vacio";
    aviso.textContent = "No hay puestos de esa categoría este mes. Pulsa «Todas» para ver la feria completa.";
    contenedor.append(aviso);
    return;
  }
  lista.forEach((puesto) => contenedor.append(crearTarjeta(puesto)));
};

// Pinta solo los puestos que deja ver el filtro elegido.
const pintarSegunFiltro = () => {
  if (filtroActual === "todas") {
    pintar(puestos);
  } else {
    pintar(puestos.filter((puesto) => puesto.categoria === filtroActual));
  }
};

pintarSegunFiltro();

// ===== 5. Mensajes: qué pasó y qué hacer, con palabras =====
// El texto empieza con «No se anotó» o «Listo»: se entiende aunque no se vea el color.
const avisar = (texto, hayError) => {
  mensaje.textContent = texto;
  mensaje.className = hayError ? "error" : "ok";
  if (hayError) {
    campo.setAttribute("aria-invalid", "true"); // los lectores de pantalla avisan que ese campo tiene un problema
    campo.focus(); // el cursor vuelve al campo para corregir
  } else {
    campo.removeAttribute("aria-invalid");
  }
};

// ===== 6. Escuchar el formulario: una sola vez, fuera de pintar =====
formulario.addEventListener("submit", (evento) => {
  evento.preventDefault(); // JavaScript se encarga: el navegador no recarga la página

  const nombre = campo.value.trim(); // "  " cuenta como vacío
  const queVende = campoCategoria.value;

  // Validar ANTES de cambiar los datos.
  if (nombre === "") {
    avisar("No se anotó: escribe el nombre de tu emprendimiento.", true);
    return;
  }
  // some responde sí o no: ¿ya hay un puesto con ese nombre? Sin importar mayúsculas.
  const repetido = puestos.some((puesto) => puesto.nombre.toLowerCase() === nombre.toLowerCase());
  if (repetido) {
    avisar(`No se anotó: «${nombre}» ya tiene puesto este mes. Si es otro emprendimiento, escribe su nombre.`, true);
    return;
  }

  // Cambiar el estado y volver a pintar.
  puestos.push({ nombre, categoria: queVende, descripcion: "Inscrito hoy. Falta confirmar con la junta.", precio: null });
  pintarSegunFiltro();

  // Si el filtro elegido no deja ver el puesto nuevo, el mensaje lo dice para que nadie crea que se perdió.
  const seVe = filtroActual === "todas" || filtroActual === queVende;
  const dondeVerlo = seVe ? "" : ` Pulsa «${queVende}» o «Todas» para verlo.`;
  avisar(`Listo: «${nombre}» quedó en la lista de esta página. Es un ensayo: no se envió a la junta.${dondeVerlo}`, false);
  campo.value = "";
  campo.focus(); // listo para anotar otro sin buscar el campo
});

// ===== Reto: filtrar con botones (delegación en el contenedor) =====
// Un solo listener en #filtros atiende los cuatro botones.
filtros.addEventListener("click", (evento) => {
  const boton = evento.target.closest("button[data-filtro]");
  if (!boton) return; // el clic fue en el contenedor, no en un botón

  filtroActual = boton.dataset.filtro;
  // aria-pressed dice cuál botón está activo; el CSS lo usa para pintarlo.
  filtros.querySelectorAll("button").forEach((b) => b.setAttribute("aria-pressed", String(b === boton)));
  pintarSegunFiltro();
});

// ===== Registro de pruebas: lo que esperaba y lo que pasó =====
// Recargué (F5) antes del caso 1 y no recargué entre casos.
// Caso 1 · vacío     · entrada: "" (o solo espacios)
//                    · esperado: no aparece tarjeta; mensaje con qué escribir; cursor en el campo
//                    · observado: «No se anotó: escribe el nombre de tu emprendimiento.» Siguen 3 tarjetas, cursor en el campo.
// Caso 2 · válido    · entrada: "Empanadas Doña Marta", Comida
//                    · esperado: cuarta tarjeta con «Precio por confirmar»; mensaje que no dice «enviado»
//                    · observado: aparece la tarjeta; «Listo: … quedó en la lista de esta página. Es un ensayo: no se envió a la junta.»
// Caso 3 · repetido  · entrada: "empanadas doña marta" (el mismo, en minúsculas)
//                    · esperado: no se repite la tarjeta; mensaje que dice que ya tiene puesto y qué hacer
//                    · observado: siguen 4 tarjetas; «No se anotó: «empanadas doña marta» ya tiene puesto este mes. …»
// Caso extra · filtro · pulsé «Artesanías» y anoté "Dulces de la Abuela", Comida
//                    · esperado: no se ve en Artesanías, pero el mensaje dice dónde verlo
//                    · observado: «… Pulsa «Comida» o «Todas» para verlo.» Al pulsar «Comida» aparece debajo de los otros dos puestos de comida.
