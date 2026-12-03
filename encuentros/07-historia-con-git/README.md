# Encuentro 7 · Historia con Git

**Pregunta del día:** ¿cuál de tus versiones es la que funciona, y cómo vuelves a ella?

Hoy todo pasa en tu computador: todavía no se sube nada a internet.

## Antes de empezar

Abre una terminal (**Git Bash** en Windows, **Terminal** en macOS) y escribe:

```bash
git --version
git config --global user.name "Tu nombre"
git config --global user.email "tucorreo@ejemplo.com"
git config --global init.defaultBranch main
```

Opcional, si tienes VS Code: `git config --global core.editor "code --wait"`.

## El repo de práctica del café

| Archivo | Qué es |
|---|---|
| [`cafe-practica.zip`](cafe-practica.zip) | **Vía principal.** La carpeta `cafe-practica` ya con un commit y con cambios guardados en disco pero sin commit. Extráela y abre una terminal dentro |
| [`crear_repo_practica.sh`](crear_repo_practica.sh) | Alternativa: crea la misma carpeta en Git Bash o macOS: `bash crear_repo_practica.sh` (acepta un nombre de carpeta) |
| [`crear_repo_practica.ps1`](crear_repo_practica.ps1) | Alternativa: crea la misma carpeta en PowerShell: `.\crear_repo_practica.ps1` (si Windows lo bloquea: `powershell -ExecutionPolicy Bypass -File .\crear_repo_practica.ps1`) |

> El repo de práctica va en un `.zip` o se crea con el script porque un repositorio de Git no se guarda dentro de otro.

## Tu turno, paso a paso

1. **Tres zonas.** `git status` → `git init` (si no hay repo) → `git add .` → `git commit -m "Primera versión de mi página"` → `git log --oneline`.
2. **Qué entra al commit.** Cambia dos archivos, prepara solo uno con `git add`, predice qué dirá `git status` y compara `git diff` con `git diff --staged`.
3. **Mensajes.** Dicen qué cambió, empiezan con un verbo y son de una línea; un commit es un cambio coherente: «Limita la reserva a 2 tazas por persona», no «cambios».
4. **Ramas.** `git switch -c mejora-titulo` → cambio → commit → `git switch main` (el archivo vuelve a como estaba) → `git merge mejora-titulo` → **prueba tu página** → `git log -8 --oneline --graph --decorate --all`. Si Git dice `Fast-forward`, `main` no había avanzado y no hay commit de fusión: es correcto.
5. **Tu release v1.1 (estrategias de ramificación).** Una release al estilo Gitflow en `cafe-practica`: paso 0 (`git status`, `git switch main`, `git branch`; si `aviso-cata` ya está integrada, `git branch -d aviso-cata`; si no, déjala quieta) → `git switch -c develop` → `git switch -c feature/horario` → cambio y commit → `git switch develop` → `git merge --no-ff feature/horario -m "Integra feature/horario"` → `git switch -c release/1.1` → «Versión 1.1» en el pie y commit → `git switch main` → `git merge --no-ff release/1.1 -m "Publica la versión 1.1"` → `git tag -a v1.1 main -m "Versión 1.1"` → `git switch develop` → `git merge --no-ff release/1.1 -m "Trae la versión 1.1 a develop"` → `git branch -d feature/horario release/1.1`. Comprueba con `git tag` (debe mostrar `v1.1`) y `git --no-pager log -8 --oneline --graph --all --decorate`. La etiqueta identifica el commit que se despliega; en versión semántica completa `v1.1` sería `1.1.0`. Con `-m` en cada `merge` no se abre ningún editor. Si te sobra: `hotfix/1.1.1` desde `main`, que vuelve a `main` (`v1.1.1`) y a `develop`. Los pasos con lo que debes ver están en la [página del material](https://live.maikoldiaz.dev/desarrollo-web/07/material/#v4).

## Estrategias de ramificación

Una estrategia es el acuerdo del equipo sobre qué ramas existen, cuánto viven, cómo llega el código a QA y a producción, y cómo se arregla producción sin frenar lo nuevo. Hoy vemos dos, con Ana y Beto (dos desarrolladores del café):

- **Trunk-based:** una sola rama de larga duración (`main`), ramas de horas, integración varias veces al día con revisión y pruebas automáticas; el trabajo a medias entra a `main` si pasa las pruebas y no cambia nada con el *feature flag* apagado (`FEATURES.saturdayTasting`; en un proyecto real el valor se lee en tiempo de ejecución de la configuración de cada ambiente, no del código); un solo build que pasa por dev, QA y producción.
- **Gitflow:** `main` (producción, con etiquetas) y `develop` (lo próximo) siempre vivas; `feature/…` desde `develop`; `release/…` con congelamiento para QA; `hotfix/…` desde `main`, que vuelve a `main` (con etiqueta) y a `develop` (con una release abierta, va a la release, que luego baja a `develop`).
- **Cuando QA rechaza la release** (Gitflow): el arreglo se hace en `release/…` y baja a `develop`; si se rechaza una feature entera, `git revert -m 1 <unión>` en la release, y como el revert baja con ella y borra la feature de `develop`, se «revierte el revert» (`git revert <código del revert>`); devolver todo a `develop` y volver a cortar hace crecer la release. Comandos probados: [material](https://live.maikoldiaz.dev/desarrollo-web/07/material/#release-rechazada).

Dev, QA y producción, feature flags, preguntas frecuentes (llevar solo mis cambios, `cherry-pick`, `--no-ff` frente a squash y rebase, versión semántica…), otras estrategias (GitHub Flow, GitLab Flow, Release Flow / OneFlow, forks) y una tabla para elegir están en la [página del material](https://live.maikoldiaz.dev/desarrollo-web/07/material/#estrategias).

## Para después

- **Trunk-based con un feature flag** en tu café (sobre una copia del café anterior a Gitflow; el flag vive en `config.js`): [material](https://live.maikoldiaz.dev/desarrollo-web/07/material/#trunk-despues).
- **La clave fuera del seguimiento.** `config.js` en `.gitignore` evita seguimiento nuevo, pero no borra lo ya registrado: `git status` limpio no prueba nada. Secuencia: `.gitignore` → `git add .gitignore` → `git rm --cached config.js` → `git diff --staged` → commit. Verifica con `git ls-files -- config.js` (vacío) y `git check-ignore -v config.js` (nombra la regla). `git log -p -- config.js` todavía muestra la clave del primer commit: si era real, cámbiala.

## Si tu pantalla se ve distinta

- Los mensajes de Git pueden salir en español («En la rama main», «Cambios a ser confirmados»): es el mismo contenido.
- Si la rama se llama `master`, usa ese nombre o renómbrala con `git branch -m master main`.
- `warning: LF will be replaced by CRLF` es un aviso de Windows sobre finales de línea, no un error.
- Si olvidas `-m` en `git commit`, se abre un editor (Vim en Git Bash): pulsa `i`, escribe el mensaje, `Esc`, `:wq` y Enter; para cancelar, `Esc`, `:cq` y Enter.
- Al hacer `git merge` sin `-m` puede abrirse el mismo editor con «Merge branch…»: `Esc`, `:wq` y Enter lo acepta (para deshacer la unión, `:cq` y luego `git merge --abort`).
- En Windows PowerShell 5.1, `echo config.js > .gitignore` guarda en UTF-16 y Git no lo lee bien; usa Git Bash o VS Code.

## Casos cortos

En la [página del material del encuentro](https://live.maikoldiaz.dev/desarrollo-web/07/material/#casos): ¿qué entra al commit?, ¿qué dice este log?, el archivo que no se ignora, lee el grafo y predice.
