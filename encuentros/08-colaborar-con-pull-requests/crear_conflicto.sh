#!/usr/bin/env bash
# Crea, dentro de tu cafe-practica, dos pares de ramas de «dos baristas» que cambian LA MISMA línea:
#   v60      ana-v60-price y juan-v60-description        (la línea del V60 en app.js)
#   horario  ana-saturday-hours y juan-saturday-tasting  (la línea del horario del sábado en index.html: la apertura heredada del encuentro 7, 7:00 a. m., contra el horario del café, 8:00 a. m.)
# Uso, dentro de cafe-practica y con todo registrado:  bash crear_conflicto.sh [v60|horario]   (sin argumento, los dos pares)
set -eu
which="${1:-todo}"
case "$which" in todo|v60|horario) ;; *) echo "Uso: bash crear_conflicto.sh [v60|horario]"; exit 1;; esac
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Entra primero a tu carpeta cafe-practica (cd cafe-practica)."; exit 1; }
if [ -n "$(git status --porcelain -uno)" ]; then echo "Tienes cambios sin registrar. Haz commit o git stash y vuelve a correr el script."; git status -s; exit 1; fi
git switch -q main 2>/dev/null || { echo "No encuentro la rama main. Si se llama master: git branch -m master main"; exit 1; }

# Antes de crear una rama comprueba que la línea esté tal como la dejó el encuentro 7: need <archivo> <texto>
need() { if ! grep -qF -- "$2" "$1"; then echo "No encontré «$2» en $1. ¿Ya la cambiaste? Usa ponerse_al_dia.sh para partir de un estado limpio."; exit 1; fi; }
# Cambia una línea de un archivo: replace <archivo> <línea que contiene> <texto viejo> <texto nuevo>; falla si no la encuentra.
replace() {
  awk -v key="$2" -v old="$3" -v new="$4" '{ if (index($0, key) > 0 && (i = index($0, old)) > 0) $0 = substr($0, 1, i - 1) new substr($0, i + length(old)); print }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}
# Añade una línea justo después de la que contiene el texto: after <archivo> <texto> <línea nueva>
after() { awk -v key="$2" -v add="$3" '{ print } index($0, key) > 0 { print add }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"; }

if [ "$which" = todo ] || [ "$which" = v60 ]; then
  if git show-ref --verify --quiet refs/heads/ana-v60-price; then echo "Ya existe la rama ana-v60-price: no la creo otra vez."; else
    need app.js 'price: 9000, reservable: true }'
    git switch -q -c ana-v60-price main
    replace app.js 'V60' 'price: 9000, reservable: true }' 'price: 10000, reservable: true }'
    git add app.js
    git -c user.name=Ana -c user.email=ana@cafeladera.example commit -q -m 'Sube el precio del V60 a $10.000'
    git switch -q main
  fi
  if git show-ref --verify --quiet refs/heads/juan-v60-description; then echo "Ya existe la rama juan-v60-description: no la creo otra vez."; else
    need app.js 'price: 9000, reservable: true }'
    git switch -q -c juan-v60-description main
    replace app.js 'V60' 'price: 9000, reservable: true }' 'price: 9000, reservable: true, description: "Filtro limpio, notas de panela y cítricos" }'
    after app.js 'item.textContent = `${product.name} · ${formatPrice(product.price)}`;' '    if (product.description) item.textContent += ` · ${product.description}`;'
    git add app.js
    git -c user.name=Juan -c user.email=juan@cafeladera.example commit -q -m 'Agrega la descripción de sabor del V60 a la carta'
    git switch -q main
  fi
fi
if [ "$which" = todo ] || [ "$which" = horario ]; then
  if git show-ref --verify --quiet refs/heads/ana-saturday-hours; then echo "Ya existe la rama ana-saturday-hours: no la creo otra vez."; else
    need index.html 'Los sábados abrimos desde las 7:00 a. m.</p>'
    git switch -q -c ana-saturday-hours main
    replace index.html 'Los sábados' 'Los sábados abrimos desde las 7:00 a. m.</p>' 'Los sábados abrimos desde las 8:00 a. m.</p>'
    git add index.html
    git -c user.name=Ana -c user.email=ana@cafeladera.example commit -q -m 'Corrige la apertura del sábado a las 8:00 a. m.'
    git switch -q main
  fi
  if git show-ref --verify --quiet refs/heads/juan-saturday-tasting; then echo "Ya existe la rama juan-saturday-tasting: no la creo otra vez."; else
    need index.html 'Los sábados abrimos desde las 7:00 a. m.</p>'
    git switch -q -c juan-saturday-tasting main
    replace index.html 'Los sábados' 'Los sábados abrimos desde las 7:00 a. m.</p>' 'Los sábados abrimos desde las 7:00 a. m. · Cata a las 3:00 p. m.</p>'
    git add index.html
    git -c user.name=Juan -c user.email=juan@cafeladera.example commit -q -m 'Avisa la hora de la cata en el horario del sábado'
    git switch -q main
  fi
fi

echo "Listo. Estás en main y tienes estas ramas nuevas:"
git branch --list "ana-*" "juan-*"
echo "Cada par cambia la misma línea. Comprueba con:  git diff main ana-v60-price   y   git diff main juan-v60-description"
