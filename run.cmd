@echo off
rem One command to run the whole system on Windows (PowerShell, cmd or the VS Code terminal):
rem
rem     .\run          build, start, seed, open http://localhost:8018/dashboard/
rem     .\run stop     stop everything (data is kept)
rem
rem Needs only Docker Desktop running. Safe to run again at any time.
setlocal
cd /d "%~dp0"

set "COMPOSE=docker compose -f deploy/docker-compose.yml"
if not defined WEB_PORT set "WEB_PORT=8018"

if /i "%~1"=="stop" (
    %COMPOSE% down
    exit /b %errorlevel%
)

docker info >nul 2>&1
if errorlevel 1 (
    echo Docker is not running. Open Docker Desktop, wait for "Engine running", then run .\run again.
    exit /b 1
)

if not exist deploy\.env (
    copy deploy\.env.example deploy\.env >nul
    echo Created deploy\.env
)

rem Every checkout uses the same containers. "up" recreates them from this folder when
rem they were made from another one, and removes leftovers no longer in the compose file.
echo Starting the services, the first run takes a few minutes...
%COMPOSE% up --build --detach --wait --remove-orphans web worker beat
if errorlevel 1 (
    echo.
    echo First try failed, often a slow download. Trying once more, finished downloads are kept...
    %COMPOSE% up --build --detach --wait --remove-orphans web worker beat
)
if errorlevel 1 (
    docker image inspect spu-dental-backend:dev >nul 2>&1 && (
        echo.
        echo The build could not finish. Starting with the image built last time instead...
        %COMPOSE% up --no-build --detach --wait --remove-orphans web worker beat
    )
)
if errorlevel 1 (
    echo.
    echo Start failed. The web server log:
    %COMPOSE% logs --tail 40 web
    exit /b 1
)

echo Loading the setup data and the demo users...
%COMPOSE% exec -T web python manage.py seed_defaults || exit /b 1
%COMPOSE% exec -T web python manage.py seed_academics || exit /b 1
%COMPOSE% exec -T web python manage.py create_demo_users || exit /b 1

echo.
echo Ready: http://localhost:%WEB_PORT%/dashboard/
echo Log in as demo_dean (or demo_super_admin, demo_reception, ...), password Spu-Demo-2026
echo Stop with: .\run stop
start "" "http://localhost:%WEB_PORT%/dashboard/"
endlocal
