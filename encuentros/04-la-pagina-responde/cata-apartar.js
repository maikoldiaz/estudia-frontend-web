// ===== 1. Datos =====
let catas = [
  { titulo: "Cafés de Urrao", horario: "Sábado · 10:00 a. m.", proceso: "Lavados", disponible: true },
  { titulo: "Honey de Jardín", horario: "Sábado · 2:00 p. m.", proceso: "Honey", disponible: false },
  { titulo: "Naturales de Ciudad Bolívar", horario: "Sábado · 4:00 p. m.", proceso: "Naturales", disponible: false },
  { titulo: "Geisha de la finca", horario: "Domingo · 10:00 a. m.", proceso: "Lavados", disponible: true },
  { titulo: "Fermentados de Betania", horario: "Domingo · 2:00 p. m.", proceso: "Naturales", disponible: true },
  { titulo: "Café con panela", horario: "Domingo · 4:00 p. m.", proceso: "Para empezar", disponible: true },
];

let apartadas = [];

// ===== 2. Dónde se muestran =====
const contenedor = document.querySelector("#catas");
const conteo = document.querySelector("#conteo");
const formulario = document.querySelector("#form-apartar");
const campoPersona = document.querySelector("#persona");
const campoCata = document.querySelector("#cata");
const aviso = document.querySelector("#aviso");
const listaApartadas = document.querySelector("#apartadas");

// ===== 3. Cómo se ve una cata =====
const crearTarjeta = ({ titulo, horario, proceso, disponible }) => {
  const tarjeta = document.createElement("article");
  tarjeta.className = disponible ? "cata" : "cata ocupada";

  const nombre = document.createElement("h3");
  nombre.textContent = titulo;

  const datos = document.createElement("p");
  datos.textContent = `${horario} · ${proceso}`;

  const estado = document.createElement("p");
  estado.className = "estado";
  estado.textContent = disponible ? "Disponible" : "Ya apartada";

  tarjeta.append(nombre, datos, estado);
  return tarjeta;
};

// ===== 4. Pintar =====
const pintar = (lista) => {
  contenedor.replaceChildren();
  conteo.textContent = `Mostrando ${lista.length} de ${catas.length} catas`;
  lista.forEach((cata) => contenedor.append(crearTarjeta(cata)));
};

const pintarApartadas = () => {
  listaApartadas.replaceChildren();
  apartadas.forEach(({ persona, titulo }) => {
    const item = document.createElement("li");
    item.textContent = `${titulo} · para ${persona}`;
    listaApartadas.append(item);
  });
};

// Las opciones del formulario: las catas disponibles al abrir la página.
catas
  .filter((cata) => cata.disponible)
  .forEach((cata) => {
    const opcion = document.createElement("option");
    opcion.textContent = cata.titulo;
    campoCata.append(opcion);
  });

// ===== 5. Apartar =====
formulario.addEventListener("submit", (evento) => {
  evento.preventDefault();
  const persona = campoPersona.value.trim();
  const titulo = campoCata.value;

  if (persona === "") {
    campoPersona.style.borderColor = "red";
    return;
  }
  campoPersona.style.borderColor = "";

  const cata = catas.find((c) => c.titulo === titulo);
  cata.disponible = false;
  apartadas.push({ persona, titulo });

  pintar(catas);
  pintarApartadas();
  aviso.textContent = "¡Reserva enviada al café! Te llegará un correo de confirmación.";
});

pintar(catas);
pintarApartadas();
