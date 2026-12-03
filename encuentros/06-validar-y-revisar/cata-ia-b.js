// ===== 1. Constantes y Datos Iniciales =====
const CUPOS_TOTALES = 8;
const CUPOS_POR_PERSONA = 2;
const PRECIO = 45000;

/** @type {Array<{nombre: string, cupos: number}>} */
let apartados = [
  { nombre: "Ana", cupos: 2 },
];

// ===== 2. Selectores del DOM =====
const $ = (selector) => document.querySelector(selector);

const formulario = $('form#form-cata');
const campoNombre = $('input#nombre');
const campoCupos = $('input#cupos');
const mensaje = $('p#mensaje');
const libresTexto = $('span#cupos-libres');
const listaApartados = $('ul#lista-apartados');

// ===== 3. Utilidades y Cálculos =====

/** @returns {number} El total de cupos apartados. */
const cuposTomados = () => apartados.reduce((acc, a) => acc + a.cupos, 0);

/** @returns {number} Cupos actuales de un nombre específico. */
const cuposDe = (nombre) => 
  apartados.filter(a => a.nombre.toLowerCase() === nombre.toLowerCase())
          .reduce((acc, a) => acc + a.cupos, 0);

const palabraCupos = (n) => (n === 1 ? "cupo" : "cupos");
const pesos = (valor) => `$${valor.toLocaleString("es-CO")}`;

// ===== 4. Renderizado (Pintar) =====

const pintar = () => {
  // Renderizar lista de apartados
  listaApartados.innerHTML = ''; // Más limpio que replaceChildren() en este caso simple
  apartados.forEach(({ nombre, cupos }) => {
    const item = document.createElement("li");
    item.textContent = `${nombre} · ${cupos} ${palabraCupos(cupos)}`;
    listaApartados.appendChild(item);
  });

  // Actualizar contador de cupos libres
  const libres = CUPOS_TOTALES - cuposTomados();
  libresTexto.textContent = `Quedan ${libres} de ${CUPOS_TOTALES} cupos para el sábado.`;
};

/** 
 * Muestra un mensaje en el elemento de mensaje.
 * @param {"error" | "ok"} tipo - El tipo de mensaje.
 * @param {string} texto - El texto a mostrar.
 */
const mostrar = (tipo, texto) => {
  // Usa un objeto de mapeo para el prefijo
  const prefijos = { error: "No se apartó: ", ok: "Listo: " };
  
  mensaje.className = tipo;
  mensaje.textContent = `${prefijos[tipo]}${texto}`;
};

// ===== 5. Validación de Entradas =====

/**
 * Valida los datos del nuevo cupo.
 * @param {string} nombre - Nombre ingresado.
 * @param {number} cupos - Cupos deseados.
 * @returns {{campo: HTMLElement, texto: string} | null} El problema o null si es válido.
 */
const validar = (nombre, cupos) => {
  if (!nombre) {
    return { campo: campoNombre, texto: "Escribe tu nombre para apartar el cupo." };
  }
  if (!Number.isInteger(cupos) || cupos < 1 || cupos > CUPOS_POR_PERSONA) {
    return { campo: campoCupos, texto: `Puedes apartar 1 o ${CUPOS_POR_PERSONA} cupos.` };
  }
  
  const yaTiene = cuposDe(nombre);
  if (yaTiene + cupos > CUPOS_POR_PERSONA) {
    return { campo: campoNombre, texto: `${nombre} ya tiene ${yaTiene} ${palabraCupos(yaTiene)} y el máximo es ${CUPOS_POR_PERSONA} por nombre.` };
  }
  
  const libres = CUPOS_TOTALES - cuposTomados();
  if (cupos > libres) {
    return { campo: campoCupos, texto: libres === 0 ? "Ya no quedan cupos disponibles." : `Solo quedan ${libres} cupos.` };
  }
  
  return null;
};

// ===== 6. Manejador de Eventos =====

formulario.addEventListener("submit", (evento) => {
  evento.preventDefault();

  const nombre = campoNombre.value.trim();
  const cupos = parseInt(campoCupos.value);

  const problema = validar(nombre, cupos);
  
  if (problema) {
    mostrar("error", problema.texto);
    problema.campo.focus();
    return;
  }

  // Lógica de éxito
  apartados.push({ nombre, cupos });
  pintar();
  
  const mensajeExito = `${cupos} ${palabraCupos(cupos)} para ${nombre}. Total: ${pesos(cupos * PRECIO)}. Es un ensayo: quedó en esta página.`;
  mostrar("ok", mensajeExito);
  
  // Limpiar y enfocar para el siguiente ingreso
  campoNombre.value = '';
  campoCupos.value = '';
  campoNombre.focus();
});

// ===== Inicialización =====
pintar();
