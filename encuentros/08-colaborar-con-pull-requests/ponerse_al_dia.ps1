# Deja la carpeta cafe-practica en el estado con el que terminó el encuentro 7:
# rama main, rama develop y la etiqueta v1.1 (config.js fuera del seguimiento, con config.example.js).
# Uso (PowerShell):  .\ponerse_al_dia.ps1 [carpeta]   (por defecto: cafe-practica)
# Si Windows bloquea el script:  powershell -ExecutionPolicy Bypass -File .\ponerse_al_dia.ps1
# Si ya tienes tu propia cafe-practica y funciona, NO lo necesitas: úsala.
param([string]$Dir = "cafe-practica")
$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$gitVars = "GIT_AUTHOR_NAME", "GIT_AUTHOR_EMAIL", "GIT_AUTHOR_DATE", "GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL", "GIT_COMMITTER_DATE"
# Ejecuta git y detiene el script si falla (PowerShell 5.1 no lo hace solo con programas externos).
function Invoke-Git {
  $previous = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  & git @args
  $code = $LASTEXITCODE; $ErrorActionPreference = $previous
  if ($code -ne 0) { throw "git $($args -join ' ') falló con código $code" }
}
# Pregunta algo a git sin que su mensaje de error detenga el script: devuelve $true si el comando funcionó.
function Test-Git {
  $previous = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  & git @args 2>$null | Out-Null
  $ok = ($LASTEXITCODE -eq 0); $ErrorActionPreference = $previous
  return $ok
}
# Los mensajes con tildes viajan por un archivo UTF-8: PowerShell 5.1 los daña si van como argumento.
function Invoke-GitMsg($gitArgs, $text) {
  $msgFile = Join-Path ([System.IO.Path]::GetTempPath()) "mensaje-git.txt"
  [System.IO.File]::WriteAllText($msgFile, $text, $utf8)
  Invoke-Git @gitArgs -F $msgFile
  Remove-Item $msgFile
}
function Save($name, $text) { [System.IO.File]::WriteAllText((Join-Path (Get-Location).Path $name), ($text -replace "`r`n", "`n"), $utf8) }
if (Test-Path $Dir) { Write-Host "Ya existe $Dir. Usa tu carpeta, o elige otro nombre: .\ponerse_al_dia.ps1 otra-carpeta"; exit 1 }
if (Test-Git rev-parse --is-inside-work-tree) { Write-Host "Estás dentro de un repositorio de Git. Sal de él (cd ..) y vuelve a correr el script."; exit 1 }
New-Item -ItemType Directory -Path $Dir | Out-Null
Push-Location $Dir
try {
# Las fechas y el autor de estos commits son fijos: así todos parten del mismo historial.
$env:GIT_AUTHOR_NAME = "La Ladera Web"; $env:GIT_AUTHOR_EMAIL = "web@cafeladera.example"; $env:GIT_COMMITTER_NAME = "La Ladera Web"; $env:GIT_COMMITTER_EMAIL = "web@cafeladera.example"

Invoke-Git init '-q'
Invoke-Git symbolic-ref HEAD 'refs/heads/main'
Save 'index.html' @'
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
'@
Save 'styles.css' @'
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
'@
Save 'app.js' @'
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
'@
Save 'config.js' @'
// Valores del sitio que cambian de un entorno a otro
const CONFIG = {
  mapsKey: "mapas-ladera-4d71c9e2",
};
'@
Invoke-Git add .
$env:GIT_AUTHOR_DATE = "2026-11-30T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-11-30T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Primera versión de la carta y las reservas"
Save 'app.js' @'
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
'@
Save 'index.html' @'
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
'@
Invoke-Git add app.js index.html
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Limita la reserva a 2 tazas por persona y lo avisa en la página"
Save 'styles.css' @'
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
'@
Invoke-Git add styles.css
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Pinta de naranja el botón Reservar"
Invoke-Git switch '-q' '-c' cata-sabado
Save 'index.html' @'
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
    <section id="tasting">
      <h2>Cata del sábado</h2>
      <p>Sábado a las 3:00 p. m. · 8 cupos · Pregunta en la barra.</p>
    </section>
  </main>
  <footer>
    <p>Café La Ladera · Todos los días, 8:00 a. m. a 8:00 p. m.</p>
  </footer>
</body>
</html>
'@
Invoke-Git add index.html
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Anuncia la cata del sábado con 8 cupos"
Invoke-Git switch '-q' main
Save 'styles.css' @'
body {
  line-height: 1.4;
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
'@
Invoke-Git add styles.css
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Aumenta el espacio entre líneas"
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("merge", "-q", "cata-sabado") "Merge branch 'cata-sabado'"
Invoke-Git branch '-q' '-d' cata-sabado
Save '.gitignore' @'
config.js
'@
Invoke-Git rm '-q' '--cached' config.js
Invoke-Git add .gitignore
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Deja de registrar config.js y agrega .gitignore"
Save 'config.example.js' @'
// Copia este archivo como config.js y escribe tu propia clave
const CONFIG = {
  mapsKey: "pon-aqui-tu-clave",
};
'@
Invoke-Git add config.example.js
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Agrega config.example.js como modelo sin clave"
Invoke-Git switch '-q' '-c' develop
Invoke-Git switch '-q' '-c' 'feature/horario'
Save 'index.html' @'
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
    <section id="tasting">
      <h2>Cata del sábado</h2>
      <p>Sábado a las 3:00 p. m. · 8 cupos · Pregunta en la barra.</p>
    </section>
  </main>
  <footer>
    <p>Café La Ladera · Todos los días, 8:00 a. m. a 8:00 p. m.</p>
    <p>Los sábados abrimos desde las 7:00 a. m.</p>
  </footer>
</body>
</html>
'@
Invoke-Git add index.html
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Agrega el horario de los sábados en el pie"
Invoke-Git switch '-q' develop
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("merge", "-q", "--no-ff", "feature/horario") "Integra feature/horario"
Invoke-Git switch '-q' '-c' 'release/1.1'
Save 'index.html' @'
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
    <section id="tasting">
      <h2>Cata del sábado</h2>
      <p>Sábado a las 3:00 p. m. · 8 cupos · Pregunta en la barra.</p>
    </section>
  </main>
  <footer>
    <p>Versión 1.1</p>
    <p>Café La Ladera · Todos los días, 8:00 a. m. a 8:00 p. m.</p>
    <p>Los sábados abrimos desde las 7:00 a. m.</p>
  </footer>
</body>
</html>
'@
Invoke-Git add index.html
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("commit", "-q") "Prepara la versión 1.1"
Invoke-Git switch '-q' main
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("merge", "-q", "--no-ff", "release/1.1") "Publica la versión 1.1"
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("tag", "-a", "v1.1") "Versión 1.1"
Invoke-Git switch '-q' develop
$env:GIT_AUTHOR_DATE = "2026-12-03T10:00:00-05:00"; $env:GIT_COMMITTER_DATE = "2026-12-03T10:00:00-05:00"
Invoke-GitMsg @("merge", "-q", "--no-ff", "release/1.1") "Trae la versión 1.1 a develop"
Invoke-Git branch '-q' '-d' 'feature/horario' 'release/1.1'
Invoke-Git switch '-q' main
} finally {
  foreach ($name in $gitVars) { Remove-Item "Env:$name" -ErrorAction SilentlyContinue }
  Pop-Location
}
Write-Host "Listo: $Dir (ramas main y develop, etiqueta v1.1, todo registrado)."
Write-Host "Entra con:  cd $Dir   y escribe:  git log --oneline --graph --all --decorate"
