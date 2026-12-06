# Crea, dentro de tu cafe-practica, dos pares de ramas de «dos baristas» que cambian LA MISMA línea:
#   v60      ana-v60-price y juan-v60-description        (la línea del V60 en app.js)
#   horario  ana-saturday-hours y juan-saturday-tasting  (la línea del horario del sábado en index.html: la apertura heredada del encuentro 7, 7:00 a. m., contra el horario del café, 8:00 a. m.)
# Uso (PowerShell), dentro de cafe-practica y con todo registrado:  ..\crear_conflicto.ps1 [v60|horario]   (sin argumento, los dos pares)
# Si Windows bloquea el script:  powershell -ExecutionPolicy Bypass -File ..\crear_conflicto.ps1
param([ValidateSet("todo", "v60", "horario")][string]$Which = "todo")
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
if (-not (Test-Git rev-parse --is-inside-work-tree)) { Write-Host "Entra primero a tu carpeta cafe-practica (cd cafe-practica)."; exit 1 }
if (git status --porcelain -uno) { Write-Host "Tienes cambios sin registrar. Haz commit o git stash y vuelve a correr el script."; git status -s; exit 1 }
if (-not (Test-Git switch -q main)) { Write-Host "No encuentro la rama main. Si se llama master: git branch -m master main"; exit 1 }

# Antes de crear una rama comprueba que la línea esté tal como la dejó el encuentro 7.
function Need-Text($file, $text) {
  if (-not ([System.IO.File]::ReadAllText((Join-Path (Get-Location).Path $file), $utf8)).Contains($text)) {
    Write-Host "No encontré «$text» en $file. ¿Ya la cambiaste? Usa ponerse_al_dia.ps1 para partir de un estado limpio."; exit 1
  }
}
# Cambia una línea de un archivo; se detiene si no la encuentra.
function Replace-InLine($file, $key, $old, $new) {
  $path = Join-Path (Get-Location).Path $file
  $lines = [System.IO.File]::ReadAllText($path, $utf8) -split "`r?`n"
  $done = $false
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i].Contains($key) -and $lines[$i].Contains($old)) { $lines[$i] = $lines[$i].Replace($old, $new); $done = $true }
  }
  if (-not $done) { throw "No encontré «$old» en $file. ¿Ya la cambiaste? Usa ponerse_al_dia.ps1 para partir de un estado limpio." }
  [System.IO.File]::WriteAllText($path, ($lines -join "`n"), $utf8)
}
# Añade una línea justo después de la que contiene el texto.
function Add-After($file, $key, $add) {
  $path = Join-Path (Get-Location).Path $file
  $lines = [System.IO.File]::ReadAllText($path, $utf8) -split "`r?`n"
  $result = New-Object System.Collections.Generic.List[string]
  foreach ($line in $lines) { $result.Add($line); if ($line.Contains($key)) { $result.Add($add) } }
  [System.IO.File]::WriteAllText($path, ($result -join "`n"), $utf8)
}

if ($Which -eq "todo" -or $Which -eq "v60") {
  if (Test-Git show-ref --verify --quiet refs/heads/ana-v60-price) { Write-Host "Ya existe la rama ana-v60-price: no la creo otra vez." } else {
    Need-Text 'app.js' 'price: 9000, reservable: true }'
    Invoke-Git switch -q -c ana-v60-price main
    Replace-InLine 'app.js' 'V60' 'price: 9000, reservable: true }' 'price: 10000, reservable: true }'
    Invoke-Git add app.js
    Invoke-GitMsg @("-c", "user.name=Ana", "-c", "user.email=ana@cafeladera.example", "commit", "-q") "Sube el precio del V60 a `$10.000"
    Invoke-Git switch -q main
  }
  if (Test-Git show-ref --verify --quiet refs/heads/juan-v60-description) { Write-Host "Ya existe la rama juan-v60-description: no la creo otra vez." } else {
    Need-Text 'app.js' 'price: 9000, reservable: true }'
    Invoke-Git switch -q -c juan-v60-description main
    Replace-InLine 'app.js' 'V60' 'price: 9000, reservable: true }' 'price: 9000, reservable: true, description: "Filtro limpio, notas de panela y cítricos" }'
    Add-After 'app.js' 'item.textContent = `${product.name} · ${formatPrice(product.price)}`;' '    if (product.description) item.textContent += ` · ${product.description}`;'
    Invoke-Git add app.js
    Invoke-GitMsg @("-c", "user.name=Juan", "-c", "user.email=juan@cafeladera.example", "commit", "-q") "Agrega la descripción de sabor del V60 a la carta"
    Invoke-Git switch -q main
  }
}
if ($Which -eq "todo" -or $Which -eq "horario") {
  if (Test-Git show-ref --verify --quiet refs/heads/ana-saturday-hours) { Write-Host "Ya existe la rama ana-saturday-hours: no la creo otra vez." } else {
    Need-Text 'index.html' 'Los sábados abrimos desde las 7:00 a. m.</p>'
    Invoke-Git switch -q -c ana-saturday-hours main
    Replace-InLine 'index.html' 'Los sábados' 'Los sábados abrimos desde las 7:00 a. m.</p>' 'Los sábados abrimos desde las 8:00 a. m.</p>'
    Invoke-Git add index.html
    Invoke-GitMsg @("-c", "user.name=Ana", "-c", "user.email=ana@cafeladera.example", "commit", "-q") "Corrige la apertura del sábado a las 8:00 a. m."
    Invoke-Git switch -q main
  }
  if (Test-Git show-ref --verify --quiet refs/heads/juan-saturday-tasting) { Write-Host "Ya existe la rama juan-saturday-tasting: no la creo otra vez." } else {
    Need-Text 'index.html' 'Los sábados abrimos desde las 7:00 a. m.</p>'
    Invoke-Git switch -q -c juan-saturday-tasting main
    Replace-InLine 'index.html' 'Los sábados' 'Los sábados abrimos desde las 7:00 a. m.</p>' 'Los sábados abrimos desde las 7:00 a. m. · Cata a las 3:00 p. m.</p>'
    Invoke-Git add index.html
    Invoke-GitMsg @("-c", "user.name=Juan", "-c", "user.email=juan@cafeladera.example", "commit", "-q") "Avisa la hora de la cata en el horario del sábado"
    Invoke-Git switch -q main
  }
}

Write-Host "Listo. Estás en main y tienes estas ramas nuevas:"
git branch --list "ana-*" "juan-*"
Write-Host "Cada par cambia la misma línea. Comprueba con:  git diff main ana-v60-price   y   git diff main juan-v60-description"
