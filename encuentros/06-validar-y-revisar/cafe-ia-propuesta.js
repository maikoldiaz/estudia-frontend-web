// ===== 1. Datos =====
const productos = [
  { nombre: "V60", descripcion: "Filtrado a mano, taza limpia y aromática.", precio: 9000, reserva: true },
  { nombre: "Kyoto drip", descripcion: "Goteo en frío durante horas.", precio: 12000, reserva: true },
  { nombre: "Siphon", descripcion: "Preparado al vacío frente a ti.", precio: 14000, reserva: true },
  { nombre: "Prensa francesa", descripcion: "Sin reserva y sin límite, hasta que cerremos.", precio: 5000, reserva: false },
];

const TAZAS_POR_DIA = 50;
const TAZAS_POR_PERSONA = 2;
let reservas = []; // Se inicia vacío para que el usuario reserve.

// ===== 2. Elementos DOM =====
const lista = document.querySelector("#lista-productos");
const filtros = document.querySelector("#filtros");
const formulario = document.querySelector("#form-reserva");
const campoNombre = document.querySelector("#nombre");
const campoMetodo = document.querySelector("#metodo");
const campoTazas = document.querySelector("#tazas");
const mensaje = document.querySelector("#mensaje");
const quedan = document.querySelector("#quedan");
const listaReservas = document.querySelector("#lista-reservas");

// ===== 3. Utilidades =====
const palabraTazas = (n) => (n === 1 ? "taza" : "tazas");
const filtrarProductos = (filtro) => {
  if (filtro === "reserva") return productos.filter(p => p.reserva);
  if (filtro === "sin-reserva") return productos.filter(p => !p.reserva);
  return productos;
};

// ===== 4. Renderizado de Productos =====
const crearTarjeta = ({ nombre, descripcion, precio, reserva }) => {
  const art = document.createElement("article");
  art.className = "producto";
  
  const h3 = document.createElement("h3"); h3.textContent = nombre;
  const pDesc = document.createElement("p"); pDesc.textContent = descripcion;
  const pPrecio = document.createElement("p"); pPrecio.className = "precio"; 
    pPrecio.textContent = `$${precio.toLocaleString("es-CO")} la taza`;

  if (reserva) {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "reservar";
    btn.dataset.nombre = nombre;
    btn.textContent = `Reservar ${nombre}`;
    art.append(h3, pDesc, pPrecio, btn);
  } else {
    const nota = document.createElement("p");
    nota.textContent = "Pídela en la barra, sin reserva.";
    art.append(h3, pDesc, pPrecio, nota);
  }
  return art;
};

const pintar = (productosFiltrados) => {
  lista.replaceChildren();
  if (!productosFiltrados.length) {
    const aviso = document.createElement("p");
    aviso.className = "vacio";
    aviso.textContent = "No hay preparaciones con ese filtro.";
    lista.append(aviso);
  } else {
    productosFiltrados.forEach(p => lista.appendChild(crearTarjeta(p)));
  }
};

// ===== 5. Renderizado de Reservas y Disponibilidad =====
const pintarReservas = () => {
  listaReservas.replaceChildren();
  reservas.forEach(({ nombre, metodo, tazas }) => {
    const li = document.createElement("li");
    li.textContent = `${nombre} · ${tazas} ${palabraTazas(tazas)} de ${metodo}`;
    listaReservas.appendChild(li);
  });

  const totalReservado = reservas.reduce((sum, r) => sum + r.tazas, 0);
  const disponible = TAZAS_POR_DIA - totalReservado;
  quedan.textContent = `Quedan ${disponible} de ${TAZAS_POR_DIA} tazas con reserva para hoy.`;
};

// ===== 6. Validación =====
const validar = (nombre, tazas) => {
  if (!nombre.trim()) return { campo: campoNombre, texto: "Escribe tu nombre." };
  
  const numTazas = Number(tazas);
  if (!Number.isInteger(numTazas) || numTazas < 1 || numTazas > TAZAS_POR_PERSONA) {
    return { campo: campoTazas, texto: `Selecciona entre 1 y ${TAZAS_POR_PERSONA} tazas.` };
  }

  const yaReservado = reservas.find(r => r.nombre.toLowerCase() === nombre.toLowerCase());
  if (yaReservado) {
    const totalYa = yaReservado.tazas;
    const maximoPersona = TAZAS_POR_PERSONA - totalYa;
    
    if (numTazas > maximoPersona) {
      return { 
        campo: numTazas <= maximoPersona ? campoTazas : campoNombre, // Lógica ajustada para UX
        texto: `${nombre} ya tiene ${totalYa} tazas. Puedes añadir ${maximoPersona} más.` 
      };
    }
  }

  const libres = TAZAS_POR_DIA - reservas.reduce((s, r) => s + r.tazas, 0);
  if (numTazas > libres) {
    return { campo: campoTazas, texto: `Solo quedan ${libres} tazas hoy.` };
  }

  return null; // Todo bien
};

const mostrarMensaje = (tipo, texto) => {
  mensaje.className = ""; // Resetear clases previas si hubiera muchas
  mensaje.classList.add(tipo);
  mensaje.textContent = `${tipo === "ok" ? "Listo: " : tipo === "error" ? "Error: " : ""}${texto}`;
};

const marcarCampo = (campo) => {
  campo.setAttribute("aria-invalid", "true");
  campo.focus();
};

// ===== 7. Eventos =====

// Delegación para Filtros
filtros.addEventListener("click", (e) => {
  const btn = e.target.closest("button[data-filtro]");
  if (!btn) return;
  
  // Actualizar estado visual de botones
  Array.from(filtros.children).forEach(b => b.setAttribute("aria-pressed", String(b === btn)));
  
  pintar(filtrarProductos(btn.dataset.filtro));
});

// Delegación para Botón Reservar
lista.addEventListener("click", (e) => {
  const btn = e.target.closest("button.reservar");
  if (!btn) return;
  
  campoMetodo.value = btn.dataset.nombre;
  mostrarMensaje("info", `Elegiste ${btn.dataset.nombre}. Pon tu nombre y cantidad.`);
  campoNombre.focus();
});

// Envío del Formulario
formulario.addEventListener("submit", (e) => {
  e.preventDefault();
  const nombre = campoNombre.value.trim();
  const tazas = Number(campoTazas.value);

  // Limpiar errores visuales
  [campoNombre, campoTazas].forEach(c => c.removeAttribute("aria-invalid"));
  
  const error = validar(nombre, tazas);
  if (error) {
    mostrarMensaje("error", error.texto);
    marcarCampo(error.campo);
    return;
  }

  // Guardar reserva
  reservas.push({ nombre, metodo: campoMetodo.value, tazas });
  
  // Actualizar vista
  pintarReservas();
  mostrarMensaje("ok", `Añadida: ${nombre} (${tazas} de ${campoMetodo.value}).`);
  
  // Resetear formulario visualmente pero mantener métodos si se desea (opcional)
  campoNombre.value = ""; 
  campoTazas.value = "";
});

// Inicializar
pintar(filtrarProductos("todas"));
