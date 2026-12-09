@echo off
setlocal
cd /d "%~dp0"
title Foros TUP - Iniciador

echo ============================================
echo   Foros TUP - iniciando back y front
echo ============================================
echo.

REM --- Verificar que esten las herramientas ---
where dotnet >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se encontro dotnet. Instala el SDK de .NET 10.
    pause
    exit /b 1
)

where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se encontro npm. Instala Node.js.
    pause
    exit /b 1
)

REM --- Base de datos: crea o actualiza con las migraciones pendientes ---
echo [1/3] Actualizando la base de datos...
dotnet ef database update --project src/Infrastructure --startup-project src/Web
if errorlevel 1 (
    echo.
    echo [ERROR] No se pudo actualizar la base de datos.
    echo Si dice que no existe el comando ef, instala la herramienta con:
    echo     dotnet tool install --global dotnet-ef
    pause
    exit /b 1
)

REM --- Dependencias del front: solo la primera vez ---
if not exist "Frontend\ForosTUP\node_modules" (
    echo [2/3] Instalando dependencias del front, puede tardar un poco...
    pushd "Frontend\ForosTUP"
    call npm ci
    if errorlevel 1 (
        popd
        echo [ERROR] Fallo la instalacion de dependencias.
        pause
        exit /b 1
    )
    popd
) else (
    echo [2/3] Dependencias del front encontradas.
)

REM --- Arranque: cada parte en su propia ventana ---
echo [3/3] Abriendo la API y el front en dos ventanas...
start "API (back)" cmd /k dotnet run --project src/Web --launch-profile http

REM Espera unos segundos para que la API arranque antes que el front.
timeout /t 6 /nobreak >nul

start "Front (Vite)" /d "%~dp0Frontend\ForosTUP" cmd /k npm run dev -- --open

echo.
echo Listo. Para detener todo, cerra las dos ventanas o presiona Ctrl+C en cada una.
timeout /t 5 >nul
