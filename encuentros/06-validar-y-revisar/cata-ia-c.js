// ===== 1. Datos =====
const CUPOS_TOTALES = 8;
const CUPOS_POR_PERSONA = 2;
const PRECIO = 45000;

let apartados = [
  { nombre: "Ana", cupos: 2 },
];

// ===== 2. Dónde se muestran =====
const formulario = document.querySelector("#form-cata");
const campoNombre = document.querySelector("#nombre");
const campoCupos = document.querySelector("#cupos");
const mensaje = document.querySelector("#mensaje");
const libresTexto = document.querySelector("#cupos-libres");
const listaApartados = document.querySelector("#lista-apartados");

// ===== 3. Cuentas =====
const cuposTomados = () => {
  let total = 0;
  for (const a of apartados) {
    total += a.cupos;
  }
  return total;
};

const cuposDe = (nombre) => {
  let total = 0;
  for (const a of apartados) {
    if (a.nombre.toLowerCase() === nombre.toLowerCase()) total += a.cupos;
  }
  return total;
};

const palabraCupos = (n) => (n === 1 ? "cupo" : "cupos");
const pesos = (valor) => `$${valor.toLocaleString("es-CO")}`;

// ===== 4. Pintar =====
const pintar = () => {
  listaApartados.replaceChildren();
  apartados.forEach(({ nombre, cupos }) => {
    const item = document.createElement("li");
    item.textContent = `${nombre} · ${cupos} ${palabraCupos(cupos)}`;
    listaApartados.append(item);
  });
  libresTexto.textContent = `Quedan ${CUPOS_TOTALES - cuposTomados()} de ${CUPOS_TOTALES} cupos para el sábado.`;
};

const mostrar = (tipo, texto) => {
  const inicio = { error: "No se apartó: ", ok: "Listo: " };
  mensaje.className = tipo;
  mensaje.textContent = inicio[tipo] + texto;
};

// ===== 5. Validar: devuelve el problema, o null si todo está bien =====
const validar = (nombre, cupos) => {
  if (!nombre.trim()) return { campo: campoNombre, texto: "escribe tu nombre para apartar el cupo." };
  
  const maxPorPersona = CUPOS_POR_PERSONA;
  const totalTomados = cuposDe(nombre);
  const libres = CUPOS_TOTALES - cuposTomados();

  if (!Number.isInteger(cupos) || cupos < 1 || cupos > maxPorPersona) {
    return { campo: campoCupos, texto: `puedes apartar 1 o ${maxPorPersona} cupos.` };
  }

  if (totalTomados + cupos > maxPorPersona) {
    return { campo: campoNombre, texto: `${nombre} ya tiene ${totalTomados} ${palabraCupos(totalTomados)} y el máximo es ${maxPorPersona} por nombre.` };
  }

  if (cupos > libres) {
    return { campo: campoCupos, texto: libres === 0 ? "ya no quedan cupos." : `solo quedan ${libres} cupos.` };
  }

  return null;
};

// ===== 6. Evento =====
formulario.addEventListener("submit", (evento) => {
  evento.preventDefault();

  const nombre = campoNombre.value.trim();
  const cupos = Number(campoCupos.value);

  const problema = validar(nombre, cupos);
  if (problema) {
    mostrar("error", problema.texto);
    problema.campo.focus();
    return;
  }

  apartados.push({ nombre, cupos });
  pintar();
  mostrar("ok", `${cupos} ${palabraCupos(cupos)} para ${nombre}. Total: ${pesos(cupos * PRECIO)}. Es un ensayo: quedó en esta página.`);
  campoNombre.focus();
});

pintar();
