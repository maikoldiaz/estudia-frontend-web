#!/usr/bin/env bash
# Crea la carpeta de práctica del café: un commit inicial y, sin registrar, los cambios de la versión 2.
# Uso: bash crear_repo_practica.sh [carpeta]   (por defecto: cafe-practica)
set -eu
dir="${1:-cafe-practica}"
if [ -e "$dir" ]; then echo "Ya existe $dir. Elige otro nombre o bórrala."; exit 1; fi
mkdir "$dir"
cd "$dir"

cat > index.html <<'EOF_index_html'
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Café La Ladera</title>
  <link rel="stylesheet" href="styles.css">
  <script src="config.js"></script>
  <script src="app.js" defer></script>
</head>
<body>
  <header>
    <h1>Café La Ladera</h1>
    <p>Café de especialidad · Barrio Belén</p>
  </header>
  <main>
    <section id="menu-section">
      <h2>Nuestra carta</h2>
      <ul id="menu"></ul>
    </section>
    <section id="booking">
      <h2>Reserva tu preparación</h2>
      <form id="booking-form">
        <label for="name">Tu nombre</label>
        <input id="name" type="text" autocomplete="off">
        <label for="method">Preparación</label>
        <select id="method"></select>
        <label for="cups">Tazas</label>
        <input id="cups" type="number" value="1">
        <button type="submit">Reservar</button>
      </form>
      <p id="message" role="status"></p>
      <ul id="booking-list"></ul>
    </section>
  </main>
  <footer>
    <p>Café La Ladera · Todos los días, 8:00 a. m. a 8:00 p. m.</p>
  </footer>
</body>
</html>
EOF_index_html
cat > styles.css <<'EOF_styles_css'
body {
  font-family: Arial, Helvetica, sans-serif;
  margin: 0;
  color: #2b1d14;
  background: #fbf6ef;
}

header, footer {
  background: #3b2416;
  color: #fbf6ef;
  padding: 16px 24px;
}

header a {
  color: #fbf6ef;
}

main {
  max-width: 640px;
  margin: 0 auto;
  padding: 16px 24px;
}

form {
  display: grid;
  gap: 8px;
  max-width: 320px;
}

button {
  background: #3b2416;
  color: #fbf6ef;
  border: 0;
  border-radius: 6px;
  padding: 10px;
}

#message {
  font-weight: bold;
}
EOF_styles_css
cat > app.js <<'EOF_app_js'
// Carta y reservas del día
const products = [
  { name: "V60", price: 9000, reservable: true },
  { name: "Kyoto drip", price: 12000, reservable: true },
  { name: "Siphon", price: 14000, reservable: true },
  { name: "Prensa francesa", price: 5000, reservable: false },
];
const DAILY_CUPS = 50;
const reservations = [{ name: "Ana", method: "Kyoto drip", cups: 2 }];

const menu = document.querySelector("#menu");
const form = document.querySelector("#booking-form");
const nameField = document.querySelector("#name");
const methodField = document.querySelector("#method");
const cupsField = document.querySelector("#cups");
const message = document.querySelector("#message");
const bookingList = document.querySelector("#booking-list");

const formatPrice = (price) => `$${price.toLocaleString("es-CO")} la taza`;
const cupsToday = () => reservations.reduce((total, r) => total + r.cups, 0);

// Devuelve el texto del problema, o null si la reserva es válida.
const checkReservation = (name, cups) => {
  if (name === "") return "escribe tu nombre para anotar la reserva.";
  if (!Number.isInteger(cups) || cups < 1) return "pide al menos 1 taza.";
  const left = DAILY_CUPS - cupsToday();
  if (cups > left) return `hoy solo quedan ${left} tazas con reserva.`;
  return null;
};

const renderMenu = () => {
  menu.replaceChildren();
  products.forEach((product) => {
    const item = document.createElement("li");
    item.textContent = `${product.name} · ${formatPrice(product.price)}`;
    menu.append(item);
  });
};

const renderMethods = () => {
  products.filter((p) => p.reservable).forEach((p) => methodField.append(new Option(p.name)));
};

const renderBookings = () => {
  bookingList.replaceChildren();
  reservations.forEach(({ name, method, cups }) => {
    const item = document.createElement("li");
    item.textContent = `${name} · ${cups} ${cups === 1 ? "taza" : "tazas"} de ${method}`;
    bookingList.append(item);
  });
};

const renderMapLink = () => {
  const link = document.createElement("a");
  link.href = `https://www.google.com/maps/embed/v1/place?key=${CONFIG.mapsKey}&q=Caf%C3%A9+La+Ladera+Medell%C3%ADn`;
  link.textContent = "Cómo llegar";
  document.querySelector("header").append(link);
};

form.addEventListener("submit", (event) => {
  event.preventDefault();
  const name = nameField.value.trim();
  const cups = Number(cupsField.value);
  const problem = checkReservation(name, cups);
  if (problem) {
    message.textContent = `No se anotó: ${problem}`;
    return;
  }
  reservations.push({ name, method: methodField.value, cups });
  renderBookings();
  message.textContent = `Listo: ${cups} ${cups === 1 ? "taza" : "tazas"} de ${methodField.value} a nombre de ${name}.`;
});

renderMenu();
renderMethods();
renderBookings();
renderMapLink();
EOF_app_js
cat > config.js <<'EOF_config_js'
// Valores del sitio que cambian de un entorno a otro
const CONFIG = {
  mapsKey: "mapas-ladera-4d71c9e2",
};
EOF_config_js

# Crear la rama main en cualquier versión de Git (git init -b no existe antes de 2.28).
git init -q
git symbolic-ref HEAD refs/heads/main
git add .
GIT_AUTHOR_NAME="La Ladera Web" GIT_AUTHOR_EMAIL="web@cafeladera.example" GIT_AUTHOR_DATE="2026-11-30T10:00:00-05:00" \
GIT_COMMITTER_NAME="La Ladera Web" GIT_COMMITTER_EMAIL="web@cafeladera.example" GIT_COMMITTER_DATE="2026-11-30T10:00:00-05:00" \
  git commit -q -m "Primera versión de la carta y las reservas"

# Versión 2: cambios sin registrar
cat > index.html <<'EOF_index_html_2'
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Café La Ladera</title>
  <link rel="stylesheet" href="styles.css">
  <script src="config.js"></script>
  <script src="app.js" defer></script>
</head>
<body>
  <header>
    <h1>Café La Ladera</h1>
    <p>Café de especialidad · Barrio Belén</p>
  </header>
  <main>
    <section id="menu-section">
      <h2>Nuestra carta</h2>
      <ul id="menu"></ul>
    </section>
    <section id="booking">
      <h2>Reserva tu preparación</h2>
      <p>Máximo 2 tazas por persona al día.</p>
      <form id="booking-form">
        <label for="name">Tu nombre</label>
        <input id="name" type="text" autocomplete="off">
        <label for="method">Preparación</label>
        <select id="method"></select>
        <label for="cups">Tazas</label>
        <input id="cups" type="number" value="1">
        <button type="submit">Reservar</button>
      </form>
      <p id="message" role="status"></p>
      <ul id="booking-list"></ul>
    </section>
  </main>
  <footer>
    <p>Café La Ladera · Todos los días, 8:00 a. m. a 8:00 p. m.</p>
  </footer>
</body>
</html>
EOF_index_html_2
cat > styles.css <<'EOF_styles_css_2'
body {
  font-family: Arial, Helvetica, sans-serif;
  margin: 0;
  color: #2b1d14;
  background: #fbf6ef;
}

header, footer {
  background: #3b2416;
  color: #fbf6ef;
  padding: 16px 24px;
}

header a {
  color: #fbf6ef;
}

main {
  max-width: 640px;
  margin: 0 auto;
  padding: 16px 24px;
}

form {
  display: grid;
  gap: 8px;
  max-width: 320px;
}

button {
  background: #c25b12;
  color: #fbf6ef;
  border: 0;
  border-radius: 6px;
  padding: 10px;
}

#message {
  font-weight: bold;
}
EOF_styles_css_2
cat > app.js <<'EOF_app_js_2'
// Carta y reservas del día
const products = [
  { name: "V60", price: 9000, reservable: true },
  { name: "Kyoto drip", price: 12000, reservable: true },
  { name: "Siphon", price: 14000, reservable: true },
  { name: "Prensa francesa", price: 5000, reservable: false },
];
const DAILY_CUPS = 50;
const CUPS_PER_PERSON = 2;
const reservations = [{ name: "Ana", method: "Kyoto drip", cups: 2 }];

const menu = document.querySelector("#menu");
const form = document.querySelector("#booking-form");
const nameField = document.querySelector("#name");
const methodField = document.querySelector("#method");
const cupsField = document.querySelector("#cups");
const message = document.querySelector("#message");
const bookingList = document.querySelector("#booking-list");

const formatPrice = (price) => `$${price.toLocaleString("es-CO")} la taza`;
const cupsToday = () => reservations.reduce((total, r) => total + r.cups, 0);
const cupsOf = (name) =>
  reservations
    .filter((r) => r.name.toLowerCase() === name.toLowerCase())
    .reduce((total, r) => total + r.cups, 0);

// Devuelve el texto del problema, o null si la reserva es válida.
const checkReservation = (name, cups) => {
  if (name === "") return "escribe tu nombre para anotar la reserva.";
  if (!Number.isInteger(cups) || cups < 1) return "pide al menos 1 taza.";
  const already = cupsOf(name);
  if (already + cups > CUPS_PER_PERSON) {
    return `el máximo es ${CUPS_PER_PERSON} tazas por persona y ${name} ya tiene ${already}.`;
  }
  const left = DAILY_CUPS - cupsToday();
  if (cups > left) return `hoy solo quedan ${left} tazas con reserva.`;
  return null;
};

const renderMenu = () => {
  menu.replaceChildren();
  products.forEach((product) => {
    const item = document.createElement("li");
    item.textContent = `${product.name} · ${formatPrice(product.price)}`;
    menu.append(item);
  });
};

const renderMethods = () => {
  products.filter((p) => p.reservable).forEach((p) => methodField.append(new Option(p.name)));
};

const renderBookings = () => {
  bookingList.replaceChildren();
  reservations.forEach(({ name, method, cups }) => {
    const item = document.createElement("li");
    item.textContent = `${name} · ${cups} ${cups === 1 ? "taza" : "tazas"} de ${method}`;
    bookingList.append(item);
  });
};

const renderMapLink = () => {
  const link = document.createElement("a");
  link.href = `https://www.google.com/maps/embed/v1/place?key=${CONFIG.mapsKey}&q=Caf%C3%A9+La+Ladera+Medell%C3%ADn`;
  link.textContent = "Cómo llegar";
  document.querySelector("header").append(link);
};

form.addEventListener("submit", (event) => {
  event.preventDefault();
  const name = nameField.value.trim();
  const cups = Number(cupsField.value);
  const problem = checkReservation(name, cups);
  if (problem) {
    message.textContent = `No se anotó: ${problem}`;
    return;
  }
  reservations.push({ name, method: methodField.value, cups });
  renderBookings();
  message.textContent = `Listo: ${cups} ${cups === 1 ? "taza" : "tazas"} de ${methodField.value} a nombre de ${name}.`;
});

renderMenu();
renderMethods();
renderBookings();
renderMapLink();
EOF_app_js_2

echo "Listo: $dir (rama main, 1 commit y 3 archivos con cambios sin registrar)."
echo "Entra con:  cd $dir   y escribe:  git status"
