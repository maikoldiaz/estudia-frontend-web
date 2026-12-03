const formulario = document.querySelector("#form-reserva");
const mensaje = document.querySelector("#mensaje");

formulario.addEventListener("submit", (evento) => {
  evento.preventDefault();
  const nombre = document.querySelector("#nombre").value.trim();
  mensaje.className = "ok";
  mensaje.textContent = nombre === "" ? "Escribe tu nombre para anotar la reserva." : `Listo: reserva a nombre de ${nombre}.`;
});
