<#
.SYNOPSIS
    Instala, compila y configura mcp-server-mysql en cualquier equipo Windows.
.DESCRIPTION
    1. Verifica Node.js y npm.
    2. Instala dependencias (npm install) y compila TypeScript (npm run build -> dist/index.js).
    3. Crea .env desde .env.dist si no existe.
    4. Opcionalmente registra 'mysql-local' en ~/.gemini/config/mcp_config.json (Antigravity) en modo solo lectura por defecto.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts/setup_mcp.ps1 -ConfigureAntigravity -Database "mi_base" -User "root" -Password "mi_pass"
#>
param(
    [switch]$ConfigureAntigravity,
    [string]$ServerName = "mysql-local",
    [string]$DbHost = "127.0.0.1",
    [string]$DbPort = "3306",
    [string]$User = "root",
    [string]$Password = "",
    [string]$Database = "mi_base_de_datos"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$DistIndex = Join-Path $ProjectRoot "dist\index.js"

Write-Host "==> Proyecto: $ProjectRoot" -ForegroundColor Cyan

# 1. Verificar Node.js y npm
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw "Node.js no esta instalado. Instalalo desde https://nodejs.org/ (v18+ recomendado)."
}
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw "npm no esta disponible en PATH."
}
Write-Host "[OK] Node.js: $(node -v)" -ForegroundColor Green

# 2. Instalar dependencias y compilar
Push-Location $ProjectRoot
try {
    Write-Host "==> Instalando dependencias (npm install)..." -ForegroundColor Cyan
    npm install
    if ($LASTEXITCODE -ne 0) { throw "npm install fallo." }

    Write-Host "==> Compilando servidor MCP (npm run build)..." -ForegroundColor Cyan
    npm run build
    if ($LASTEXITCODE -ne 0) { throw "npm run build fallo." }
} finally {
    Pop-Location
}

if (-not (Test-Path $DistIndex)) {
    throw "No se genero $DistIndex tras compilar."
}
Write-Host "[OK] Compilado correctamente: $DistIndex" -ForegroundColor Green

# 3. Preparar .env local si no existe
$envFile = Join-Path $ProjectRoot ".env"
$envDist = Join-Path $ProjectRoot ".env.dist"
if (-not (Test-Path $envFile) -and (Test-Path $envDist)) {
    Copy-Item $envDist $envFile
    Write-Host "[OK] Se creo .env inicial desde .env.dist (editalo con tus credenciales locales)." -ForegroundColor Yellow
}

$distForward = ($DistIndex -replace "\\", "/")

# 4. Configurar MCP en Antigravity (opcional)
if ($ConfigureAntigravity) {
    $mcpConfigPath = Join-Path $env:USERPROFILE ".gemini\config\mcp_config.json"
    $mcpConfigDir = Split-Path -Parent $mcpConfigPath
    New-Item -ItemType Directory -Force -Path $mcpConfigDir | Out-Null

    if (Test-Path $mcpConfigPath) {
        $config = Get-Content $mcpConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
    } else {
        $config = [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
    }

    if (-not $config.mcpServers) {
        $config | Add-Member -MemberType NoteProperty -Name "mcpServers" -Value ([PSCustomObject]@{}) -Force
    }

    $serverEntry = [PSCustomObject]@{
        command = "node"
        args    = @($distForward)
        env     = [PSCustomObject]@{
            ALLOW_DDL_OPERATION    = "false"
            ALLOW_DELETE_OPERATION = "false"
            ALLOW_INSERT_OPERATION = "false"
            ALLOW_UPDATE_OPERATION = "false"
            MYSQL_DB               = $Database
            MYSQL_HOST             = $DbHost
            MYSQL_PASS             = $Password
            MYSQL_PORT             = $DbPort
            MYSQL_USER             = $User
        }
    }
    $config.mcpServers | Add-Member -MemberType NoteProperty -Name $ServerName -Value $serverEntry -Force

    $config | ConvertTo-Json -Depth 10 | Set-Content -Path $mcpConfigPath -Encoding UTF8
    Write-Host "[OK] Registrado '$ServerName' (modo solo lectura) en: $mcpConfigPath" -ForegroundColor Green
    Write-Host "     Recarga los servidores MCP o abre una nueva conversacion en Antigravity." -ForegroundColor Yellow
} else {
    Write-Host "`nBloque para agregar a tu mcp_config.json (Antigravity / Claude Code / Codex):" -ForegroundColor Yellow
    $snippet = @{
        $ServerName = @{
            command = "node"
            args    = @($distForward)
            env     = @{
                MYSQL_HOST             = $DbHost
                MYSQL_PORT             = $DbPort
                MYSQL_USER             = $User
                MYSQL_PASS             = "<TU_PASSWORD>"
                MYSQL_DB               = $Database
                ALLOW_INSERT_OPERATION = "false"
                ALLOW_UPDATE_OPERATION = "false"
                ALLOW_DELETE_OPERATION = "false"
                ALLOW_DDL_OPERATION    = "false"
            }
        }
    } | ConvertTo-Json -Depth 5
    Write-Host $snippet
    Write-Host "`nTip: ejecuta con -ConfigureAntigravity -Database <db> -User <user> -Password <pass> para registrarlo automaticamente." -ForegroundColor Cyan
}
