const boton = document.querySelector("#reservar");
const mensaje = document.querySelector("#mensaje");

boton.addEventListener("click", () => {
  const nombre = document.querySelector("#nombre").value.trim();
  mensaje.className = "ok";
  mensaje.textContent = nombre === "" ? "Escribe tu nombre para anotar la reserva." : `Listo: reserva a nombre de ${nombre}.`;
});
