<#
.SYNOPSIS
    Clona repositorios listados en el archivo .repositories.

.DESCRIPTION
    Lee el archivo .repositories ubicado en la raíz del repositorio,
    donde cada línea contiene la URL de un repositorio Git,
    y los clona en la raíz de este repositorio.
    Las líneas vacías y las que comienzan con '#' se ignoran.
#>

$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$projectRoot = Resolve-Path (Join-Path $scriptDir '..\..\..') | Select-Object -ExpandProperty Path
$reposFile = Join-Path $scriptDir '.repositories'

if (-not (Test-Path $reposFile)) {
    Write-Error "No se encontró el archivo '.repositories' en: $scriptDir"      
    exit 1
}

$lines = Get-Content $reposFile

foreach ($line in $lines) {
    $url = $line.Trim()

    # Ignorar líneas vacías y comentarios
    if ([string]::IsNullOrWhiteSpace($url) -or $url.StartsWith('#')) {
        continue
    }

    # Obtener el nombre del repositorio a partir de la URL
    $repoName = [System.IO.Path]::GetFileNameWithoutExtension(($url -split '/')[-1])
    $targetPath = Join-Path $projectRoot $repoName

    if (Test-Path $targetPath) {
        Write-Host "Ya existe '$repoName', actualizando (git pull)..." -ForegroundColor Yellow
        Push-Location $targetPath
        git pull
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Error al actualizar '$repoName'."
        } else {
            Write-Host "Actualizado exitosamente: $repoName" -ForegroundColor Green
        }
        Pop-Location
        continue
    }

    Write-Host "Clonando '$repoName' desde $url ..." -ForegroundColor Cyan      
    git clone $url $targetPath

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Error al clonar '$url'."
    } else {
        Write-Host "Clonado exitosamente: $repoName" -ForegroundColor Green     
    }
}

Write-Host "`nProceso completado." -ForegroundColor Green
