// 1. Configuración
const TOTAL = 8;
const MAXIMO_POR_PERSONA = 2;
const PRECIO = 45000;

let usuarios = []; // Reemplaza a 'apartados' para usar .reduce y .map nativos

// 2. Elementos del DOM (acceso directo)
const inputs = document.querySelectorAll("#form-cata input");
const msg = document.querySelector("#mensaje");
const lista = document.querySelector("#lista-apartados");
const dispLibres = document.querySelector("#cupos-libres");

// 3. Utilidades
const fmt = n => `$${n.toLocaleString("es-CO")}`;
const textoCupos = n => `${n} ${n === 1 ? "cupo" : "cupos"}`;
const obtenerUsuario = (nombre) => usuarios.find(u => u.nombre.toLowerCase() === nombre.toLowerCase());

// 4. Lógica Core
const validar = (nombre, cupos) => {
  if (!nombre.trim()) return { f: inputs[0], t: "Escribe tu nombre." };
  
  const usuario = obtenerUsuario(nombre);
  const totalPersonas = usuario ? usuario.cupos : 0;
  const libres = TOTAL - usuarios.reduce((s, u) => s + u.cupos, 0);

  if (cupos < 1 || cupos > MAXIMO_POR_PERSONA) 
    return { f: inputs[1], t: `Máximo ${MAXIMO_POR_PERSONA} o mínimo 1.` };
  
  if (totalPersonas + cupos > MAXIMO_POR_PERSONA) 
    return { f: inputs[0], t: `${nombre} ya tiene ${textoCupos(totalPersonas)} cupos (máx ${MAXIMO_POR_PERSONA}).` };

  if (cupos > libres) 
    return { f: inputs[1], t: libres ? `Solo quedan ${libres}` : "Ya no quedan." };
  
  return null; // Correcto
};

const actualizar = () => {
  const usados = usuarios.reduce((s, u) => s + u.cupos, 0);
  lista.textContent = usuarios.map(u => `${u.nombre}: ${u.cupos} ${textoCupos(u.cupos)}`).join(" | ");
  dispLibres.textContent = `Quedan ${TOTAL - usados} de ${TOTAL}`;
};

// 5. Manejo del Formulario
document.querySelector("#form-cata").addEventListener("submit", e => {
  e.preventDefault();
  
  const err = validar(inputs[0].value, Number(inputs[1].value));
  if (err) {
    msg.className = err.f.id === "nombre" ? "" : ""; // Resetear clase visual si es nombre o cupos
    msg.textContent = err.t;
    return err.f.focus();
  }

  const totalCupos = inputs[1].value;
  usuarios.push({ nombre: inputs[0].value.trim(), cupos: Number(totalCupos) });
  
  msg.className = "";
  msg.textContent = `✔ ${textoCupos(totalCupos)} para ${inputs[0].value}. Costo: ${fmt(totalCupos * PRECIO)}.`;
  
  // Limpiar y enfocar
  inputs[0].value = ""; 
  inputs[1].value = "";
  actualizar();
});

// Inicializar
actualizar();
