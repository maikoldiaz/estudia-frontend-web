# Encuentro 8 · Colaborar con pull requests

**Pregunta del día:** ¿qué pasa cuando dos personas cambian la misma línea?

Hoy tu café sale de tu computador: lo subes a GitHub, propones un cambio a otra persona, resuelves un conflicto y revisas.

## Antes de empezar

Necesitas una cuenta de GitHub y tu carpeta `cafe-practica` del encuentro 7 (con `main`, `develop` y la etiqueta `v1.1`).

| Archivo | Qué hace |
|---|---|
| [`ponerse_al_dia.sh`](ponerse_al_dia.sh) | Crea `cafe-practica` en el estado en que terminó el encuentro 7 (Git Bash o macOS): `bash ponerse_al_dia.sh` |
| [`ponerse_al_dia.ps1`](ponerse_al_dia.ps1) | Lo mismo en PowerShell: `.\ponerse_al_dia.ps1` |
| [`crear_conflicto.sh`](crear_conflicto.sh) | Dentro de `cafe-practica`: crea las ramas de Ana y Juan que cambian la misma línea. `bash ../crear_conflicto.sh [v60\|horario]` |
| [`crear_conflicto.ps1`](crear_conflicto.ps1) | Lo mismo en PowerShell: `..\crear_conflicto.ps1 [v60\|horario]` |

Si ya tienes tu `cafe-practica` y funciona, no necesitas `ponerse_al_dia`. Si PowerShell bloquea un script: `powershell -ExecutionPolicy Bypass -File .\ponerse_al_dia.ps1`.

## Tu turno, paso a paso

1. **Tu café en GitHub.** Repositorio nuevo y vacío en github.com, `git remote add origin URL`, `git push -u origin main`, `git push origin develop`, `git push origin --tags`. Antes: `git switch main` (el encuentro 7 puede dejarte en `develop`) y `git ls-files -- config.js` debe salir vacío. Sin cuenta: `git init --bare --initial-branch=main ../cafe-remoto.git` como remoto de ensayo.
2. **Pull request en pareja.** Fork del café de tu pareja con otro nombre (`cafe-de-mi-pareja`), `git clone URL cafe-de-mi-pareja`, `cd cafe-de-mi-pareja`, `git switch -c add-city`, un cambio pequeño, `git push -u origin add-city` y **Compare & pull request** con una descripción de qué cambia, por qué y cómo probarlo.
3. **Conflicto.** `bash ../crear_conflicto.sh`; `git merge ana-saturday-hours` en `main`; `git switch juan-saturday-tasting`; `git merge main`; lee las dos líneas y deja una que conserve las dos ideas; `git grep -n -E '^(<<<<<<<|=======|>>>>>>>)'` sin salida; abre la página; `git add` y `git commit`; `git switch main`, `git merge juan-saturday-tasting` y `git push origin main`.
4. **Revisión con respuesta.** Un comentario en una línea de la PR de tu pareja (lo bueno, un ajuste claro, cómo comprobarlo) y un commit tuyo que responde al que te dejaron.

Los pasos con lo que debes ver están en la [página del material](https://live.maikoldiaz.dev/desarrollo-web/08/material/).

## Si tu pantalla se ve distinta

- Git puede salir en español: es el mismo contenido.
- Si la rama se llama `master`: `git branch -m master main`.
- Si Git pide contraseña al hacer `push`: GitHub ya no acepta la de la cuenta; inicia sesión en la ventana del navegador que abre Git o usa un token.
- Si olvidas `-m`, se abre Vim: `Esc`, `:wq`, Enter.
- `warning: LF will be replaced by CRLF` es un aviso de Windows, no un error.
