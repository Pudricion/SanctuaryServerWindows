@echo off
for /f %%A in ('echo prompt $E^| cmd') do set "ESC=%%A"
set "C_GREEN=%ESC%[32m"
set "C_RED=%ESC%[31m"
set "C_YELLOW=%ESC%[33m"
set "C_BLUE=%ESC%[34m"
set "C_RESET=%ESC%[0m"
setlocal EnableExtensions
cd /d "%~dp0"
title SanctuaryServerWindows - Online Server Launcher

rem ============================================================
rem SANCTUARY SERVER - USER CONFIGURATION
rem ============================================================
rem
rem The following options may be customized by the user.
rem
rem [NETWORK]
rem Network settings are configured automatically from the
rem main menu. Do not edit SERVER_IP or CLIENT_NETWORK here.
rem Use the Network Configuration option instead.
rem
set "SERVER_IP="
set "CLIENT_NETWORK="
set "SERVER_INTERFACE="

rem [FIREWALL PROFILE]
rem Detected automatically from the interface that owns SERVER_IP.
rem Do not set this manually; the firewall helper re-detects it.
set "FIREWALL_PROFILE="

rem [LANGUAGE]
rem Available values: EN (English) or ES (Spanish)
set "LANG=EN"
if /i "%~1"=="/firewall-admin" if /i "%~2"=="ES" set "LANG=ES"

rem ============================================================
rem END OF USER CONFIGURATION
rem
rem INTERNAL CONFIGURATION - DO NOT MODIFY
rem The following variables and code are required for the
rem launcher to locate and manage its services correctly.
rem ============================================================
set "ROOT_DIR=%~dp0"
set "PSN_DIR=%ROOT_DIR%psn"
set "DW_DIR=%ROOT_DIR%demonware"
set "PSN_EXE=%PSN_DIR%\d3master.exe"
set "DW_EXE=%DW_DIR%\d3demonware.exe"
set "PSN_CONFIG=%PSN_DIR%\d3master.json"
set "DW_CONFIG=%DW_DIR%\d3demonware.json"
set "NETWORK_CONFIG=%ROOT_DIR%sanctuary-network.ini"

rem Load saved network settings.
if exist "%NETWORK_CONFIG%" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%NETWORK_CONFIG%") do (
        if /i "%%A"=="SERVER_IP" set "SERVER_IP=%%B"
        if /i "%%A"=="CLIENT_NETWORK" set "CLIENT_NETWORK=%%B"
        if /i "%%A"=="SERVER_INTERFACE" set "SERVER_INTERFACE=%%B"
        if /i "%%A"=="FIREWALL_PROFILE" set "FIREWALL_PROFILE=%%B"
    )
)


set "PSN_NAME=d3master.exe"
set "DW_NAME=d3demonware.exe"

rem Verified service ports used by this package.
set "TCP_PORTS=3074,31313,31315,31316"
set "UDP_PORTS=31317,31318"

rem Firewall rule names owned by this launcher.
set "FW_TCP_NAME=SanctuaryServerV3_TCP"
set "FW_UDP_NAME=SanctuaryServerV3_UDP"

rem Elevated helper entry point for firewall rule creation.
if /i "%~1"=="/firewall-admin" goto FIREWALL_ADMIN
rem Start the first-run wizard when no complete network configuration exists.
if not defined SERVER_IP goto FIRST_RUN_WIZARD
if not defined CLIENT_NETWORK goto FIRST_RUN_WIZARD
if not defined SERVER_INTERFACE goto FIRST_RUN_WIZARD
if not defined FIREWALL_PROFILE goto FIRST_RUN_WIZARD
goto MENU

:FIRST_RUN_WIZARD
set "WIZARD_MODE=1"
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo             CONFIGURACION INICIAL) else (echo                 FIRST-RUN SETUP)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo Para jugar, los equipos de los jugadores deben poder
    echo comunicarse con el equipo donde se ejecuta SanctuaryServer.
    echo.
    echo Puedes usar una red local o una red virtual como ZeroTier
    echo o Radmin VPN. Son ejemplos, no requisitos.
    echo SanctuaryServer no proporciona ni crea esa conexion.
    echo.
    echo Primero configuraremos la IP del servidor.
) else (
    echo Players' computers must be able to communicate with the
    echo computer running SanctuaryServer.
    echo.
    echo You can use a local network or a virtual network such as
    echo ZeroTier or Radmin VPN. These are examples, not requirements.
    echo SanctuaryServer does not provide or create that connection.
    echo.
    echo First, we will configure the server IP.
)
echo.
pause
goto NETWORK_CONFIG_MENU

:MENU
cls
echo %C_RESET%============================================================%C_RESET%
echo %C_RESET%                   SanctuaryServerWindows%C_RESET%
echo %C_RESET%============================================================%C_RESET%
echo.
if /i "%LANG%"=="ES" (
    echo %C_RESET%  1. Iniciar servidor%C_RESET%
    echo %C_RESET%  2. Detener servidor%C_RESET%
    echo %C_RESET%  3. Estado y health check%C_RESET%
    echo %C_RESET%  4. Monitor en vivo%C_RESET%
    echo %C_RESET%  5. Comprobador de red%C_RESET%
    echo %C_RESET%  6. Como conectar SanctuaryPort%C_RESET%
    echo %C_RESET%  7. Ayuda y preguntas frecuentes%C_RESET%
    echo %C_RESET%  8. Idioma / Language%C_RESET%
    echo %C_RESET%  9. Configuracion de red%C_RESET%
    echo %C_RESET%  A. Ajustes avanzados%C_RESET%
    echo %C_RESET%  0. Salir%C_RESET%
    echo.
) else (
    echo %C_RESET%  1. Start server%C_RESET%
    echo %C_RESET%  2. Stop server%C_RESET%
    echo %C_RESET%  3. Status and health check%C_RESET%
    echo %C_RESET%  4. Live monitor%C_RESET%
    echo %C_RESET%  5. Network compatibility checker%C_RESET%
    echo %C_RESET%  6. How to connect SanctuaryPort%C_RESET%
    echo %C_RESET%  7. Help and FAQ%C_RESET%
    echo %C_RESET%  8. Language / Idioma%C_RESET%
    echo %C_RESET%  9. Network configuration%C_RESET%
    echo %C_RESET%  A. Advanced settings%C_RESET%
    echo %C_RESET%  0. Exit%C_RESET%
    echo.
)
echo.
if /i "%LANG%"=="ES" (
    choice /c 123456789A0 /n /m "Selecciona una opcion: "
) else (
    choice /c 123456789A0 /n /m "Select an option: "
)
if errorlevel 11 goto END
if errorlevel 10 goto ADVANCED
if errorlevel 9 goto NETWORK_CONFIG_MENU
if errorlevel 8 goto LANGUAGE
if errorlevel 7 goto HELP
if errorlevel 6 goto CONNECT_GUIDE
if errorlevel 5 goto NETWORK_CHECK
if errorlevel 4 goto LIVE_MONITOR
if errorlevel 3 goto STATUS
if errorlevel 2 goto STOP
if errorlevel 1 goto START
goto MENU

:SHOW_STATUS_SUMMARY
rem Compact live status shown on the main page.
tasklist /FI "IMAGENAME eq %PSN_NAME%" 2>NUL | find /I "%PSN_NAME%" >NUL
if errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_RED%  PSN: APAGADO%C_RESET%) else (echo %C_RED%  PSN: STOPPED%C_RESET%)
) else (
    if /i "%LANG%"=="ES" (echo %C_GREEN%  PSN: PROCESO ACTIVO%C_RESET%) else (echo %C_GREEN%  PSN: PROCESS RUNNING%C_RESET%)
)
tasklist /FI "IMAGENAME eq %DW_NAME%" 2>NUL | find /I "%DW_NAME%" >NUL
if errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_RED%  Demonware: APAGADO%C_RESET%) else (echo %C_RED%  Demonware: STOPPED%C_RESET%)
) else (
    if /i "%LANG%"=="ES" (echo %C_GREEN%  Demonware: PROCESO ACTIVO - comprobando salud...%C_RESET%) else (echo %C_GREEN%  Demonware: PROCESS RUNNING - checking health...%C_RESET%)
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try {$r=Invoke-RestMethod -Uri 'http://127.0.0.1:31316/healthz' -TimeoutSec 2; if($r.ready -eq $true){exit 0}else{exit 2}} catch {exit 1}" >NUL 2>&1
    if errorlevel 1 (
        if /i "%LANG%"=="ES" (echo %C_RED%  Health check: SIN RESPUESTA / NO LISTO%C_RESET%) else (echo %C_RED%  Health check: NOT RESPONDING / NOT READY%C_RESET%)
    ) else (
        if /i "%LANG%"=="ES" (echo %C_GREEN%  Health check: SALUDABLE%C_RESET%) else (echo %C_GREEN%  Health check: HEALTHY%C_RESET%)
    )
)
exit /b

:START
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                      INICIAR SERVIDOR) else (echo                         START SERVER)
echo ============================================================
echo.
if not exist "%PSN_EXE%" (
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se encuentra psn\d3master.exe.%C_RESET%) else (echo %C_RED%ERROR: psn\d3master.exe not found.%C_RESET%)
    pause
    goto MENU
)
if not exist "%DW_EXE%" (
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se encuentra demonware\d3demonware.exe.%C_RESET%) else (echo %C_RED%ERROR: demonware\d3demonware.exe not found.%C_RESET%)
    pause
    goto MENU
)
if not exist "%PSN_CONFIG%" (
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se encuentra psn\d3master.json.%C_RESET%) else (echo %C_RED%ERROR: psn\d3master.json not found.%C_RESET%)
    pause
    goto MENU
)
if not exist "%DW_CONFIG%" (
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se encuentra demonware\d3demonware.json.%C_RESET%) else (echo %C_RED%ERROR: demonware\d3demonware.json not found.%C_RESET%)
    pause
    goto MENU
)

tasklist /FI "IMAGENAME eq %PSN_NAME%" 2>NUL | find /I "%PSN_NAME%" >NUL
if not errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_YELLOW%PSN ya esta ejecutandose. Usa Estado para comprobarlo.%C_RESET%) else (echo %C_YELLOW%PSN is already running. Use Status to check it.%C_RESET%)
    pause
    goto MENU
)
tasklist /FI "IMAGENAME eq %DW_NAME%" 2>NUL | find /I "%DW_NAME%" >NUL
if not errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_YELLOW%Demonware ya esta ejecutandose. Usa Estado para comprobarlo.%C_RESET%) else (echo %C_YELLOW%Demonware is already running. Use Status to check it.%C_RESET%)
    pause
    goto MENU
)

rem Validate that SERVER_IP is an IPv4 assigned to an active local interface.
set "SS_SERVER_IP=%SERVER_IP%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ip=$env:SS_SERVER_IP; $parsed=$null; if(-not [System.Net.IPAddress]::TryParse($ip,[ref]$parsed) -or $parsed.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork){exit 2}; $found=Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -eq $ip -and $_.AddressState -eq 'Preferred'}; if(-not $found){exit 3}; exit 0"
if errorlevel 1 (
    if /i "%LANG%"=="ES" (
        echo %C_RED%ERROR: SERVER_IP no es una IPv4 asignada a una interfaz activa.%C_RESET%
        echo %C_YELLOW%Ejecuta el Comprobador de red y corrige SERVER_IP.%C_RESET%
    ) else (
        echo %C_RED%ERROR: SERVER_IP is not an IPv4 assigned to an active interface.%C_RESET%
        echo %C_YELLOW%Run Network compatibility checker and correct SERVER_IP.%C_RESET%
    )
    pause
    goto MENU
)

rem Update the advertised address without changing other JSON settings.
set "SS_CONFIG=%DW_CONFIG%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $p=$env:SS_CONFIG; $c=Get-Content -Raw -LiteralPath $p | ConvertFrom-Json; $c.public_ip=$env:SS_SERVER_IP; $json=$c | ConvertTo-Json -Depth 30; [System.IO.File]::WriteAllText($p,$json,[System.Text.UTF8Encoding]::new($false)); exit 0"
if errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se pudo actualizar public_ip en d3demonware.json.%C_RESET%) else (echo %C_RED%ERROR: Could not update public_ip in d3demonware.json.%C_RESET%)
    pause
    goto MENU
)

if /i "%LANG%"=="ES" (echo Iniciando PSN...) else (echo Starting PSN...)
set "SS_EXE=%PSN_EXE%"
set "SS_WORKDIR=%PSN_DIR%"
set "SS_CONFIG=%PSN_CONFIG%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:SS_EXE -WorkingDirectory $env:SS_WORKDIR -ArgumentList ('-config "' + $env:SS_CONFIG + '"') -WindowStyle Hidden"
if errorlevel 1 (
    echo %C_RED%ERROR: Could not start PSN.%C_RESET%
    pause
    goto MENU
)
timeout /t 2 /nobreak >NUL

if /i "%LANG%"=="ES" (echo Iniciando Demonware...) else (echo Starting Demonware...)
set "SS_EXE=%DW_EXE%"
set "SS_WORKDIR=%DW_DIR%"
set "SS_CONFIG=%DW_CONFIG%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:SS_EXE -WorkingDirectory $env:SS_WORKDIR -ArgumentList ('-config "' + $env:SS_CONFIG + '"') -WindowStyle Hidden"
if errorlevel 1 (
    echo %C_RED%ERROR: Could not start Demonware.%C_RESET%
    pause
    goto MENU
)

timeout /t 3 /nobreak >NUL
if /i "%LANG%"=="ES" (
    echo.
    echo %C_GREEN%Se enviaron las ordenes de inicio.%C_RESET%
    echo Comprueba el estado y el health check en la pantalla principal.
) else (
    echo.
    echo %C_GREEN%Start commands were sent.%C_RESET%
    echo Check service status and health check on the main screen.
)
pause
goto MENU

:STOP
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                      DETENER SERVIDOR) else (echo                         STOP SERVER)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo %C_YELLOW%Se detendran los procesos d3master.exe y d3demonware.exe.%C_RESET%
    echo %C_YELLOW%Esto afecta a cualquier instancia con esos nombres.%C_RESET%
    choice /c SN /n /m "Continuar? [S/N]: "
) else (
    echo %C_YELLOW%This stops processes named d3master.exe and d3demonware.exe.%C_RESET%
    echo %C_YELLOW%It affects any instance with those executable names.%C_RESET%
    choice /c YN /n /m "Continue? [Y/N]: "
)
if errorlevel 2 goto MENU
taskkill /F /IM "%PSN_NAME%" >NUL 2>&1
taskkill /F /IM "%DW_NAME%" >NUL 2>&1
if /i "%LANG%"=="ES" (echo Servidor detenido (si habia procesos activos).) else (echo Stop command completed (if processes were running).)
pause
goto MENU

:STATUS
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                 ESTADO DEL SERVIDOR / SALUD) else (echo                    SERVER STATUS / HEALTH)
echo ============================================================
echo.
call :SHOW_STATUS_SUMMARY
echo.
echo TCP listener checks:
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ports=@(3074,31313,31315,31316); foreach($p in $ports){$l=Get-NetTCPConnection -State Listen -LocalPort $p -ErrorAction SilentlyContinue; if($l){Write-Host ('  TCP '+$p+': LISTENING') -ForegroundColor Green}else{Write-Host ('  TCP '+$p+': NOT LISTENING') -ForegroundColor Red}}"
echo.
if /i "%LANG%"=="ES" (
    echo Nota: el health check valida Demonware localmente.
    echo No demuestra que los jugadores remotos puedan conectarse.
) else (
    echo Note: the health check validates Demonware locally.
    echo It does not prove that remote players can connect.
)
echo.
pause
goto MENU

:LIVE_MONITOR
:LIVE_MONITOR_REFRESH
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                 MONITOR EN VIVO) else (echo                    LIVE MONITOR)
echo ============================================================
echo.
call :SHOW_LIVE_MONITOR
echo.
if /i "%LANG%"=="ES" (
    echo Actualizacion automatica cada 5 segundos.
    echo Pulsa Q para salir. Al salir se detienen las consultas.
) else (
    echo Automatic refresh every 5 seconds.
    echo Press Q to leave. Polling stops immediately when you exit.
)
echo.
choice /c QX /n /t 5 /d X /m "Q = Back / Volver"
if errorlevel 2 goto LIVE_MONITOR_REFRESH
if errorlevel 1 goto MENU
goto MENU

:SHOW_LIVE_MONITOR
rem All polling below runs only while the Live Monitor screen is visible.
tasklist /FI "IMAGENAME eq %PSN_NAME%" 2>NUL | find /I "%PSN_NAME%" >NUL
if errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_RED%PSN: DETENIDO%C_RESET%) else (echo %C_RED%PSN: STOPPED%C_RESET%)
) else (
    if /i "%LANG%"=="ES" (echo %C_GREEN%PSN: PROCESO ACTIVO%C_RESET%) else (echo %C_GREEN%PSN: PROCESS RUNNING%C_RESET%)
)
tasklist /FI "IMAGENAME eq %DW_NAME%" 2>NUL | find /I "%DW_NAME%" >NUL
if errorlevel 1 (
    if /i "%LANG%"=="ES" (echo %C_RED%Demonware: DETENIDO%C_RESET%) else (echo %C_RED%Demonware: STOPPED%C_RESET%)
) else (
    if /i "%LANG%"=="ES" (echo %C_GREEN%Demonware: PROCESO ACTIVO%C_RESET%) else (echo %C_GREEN%Demonware: PROCESS RUNNING%C_RESET%)
    powershell -NoProfile -ExecutionPolicy Bypass -Command "try {$r=Invoke-RestMethod -Uri 'http://127.0.0.1:31316/healthz' -TimeoutSec 2; if($r.ready -eq $true){exit 0}else{exit 2}} catch {exit 1}" >NUL 2>&1
    if errorlevel 1 (
        if /i "%LANG%"=="ES" (echo %C_RED%Demonware health: SIN RESPUESTA / NO LISTO%C_RESET%) else (echo %C_RED%Demonware health: NOT RESPONDING / NOT READY%C_RESET%)
    ) else (
        if /i "%LANG%"=="ES" (echo %C_GREEN%Demonware health: SALUDABLE%C_RESET%) else (echo %C_GREEN%Demonware health: HEALTHY%C_RESET%)
    )
)
echo.
rem Stats are queried only while this monitor screen is displayed.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$es=($env:LANG -eq 'ES'); try {$p=Invoke-RestMethod -Uri 'http://127.0.0.1:31319/stats' -TimeoutSec 2; if($es){Write-Host ('Sesiones conectadas: '+$p.connected_sessions); Write-Host ('Salas activas PSN: '+$p.active_rooms); Write-Host ('Miembros en salas: '+$p.room_members)}else{Write-Host ('Connected sessions: '+$p.connected_sessions); Write-Host ('PSN active rooms: '+$p.active_rooms); Write-Host ('Room members: '+$p.room_members)}} catch {if($es){Write-Host 'PSN stats: SIN RESPUESTA (N/D)' -ForegroundColor Red}else{Write-Host 'PSN stats: NOT RESPONDING (N/A)' -ForegroundColor Red}}; try {$d=Invoke-RestMethod -Uri 'http://127.0.0.1:31320/stats' -TimeoutSec 2; if($es){Write-Host ('Salas activas Demonware: '+$d.active_rooms); Write-Host ('Jugadores anunciados: '+$d.advertised_players)}else{Write-Host ('Demonware active rooms: '+$d.active_rooms); Write-Host ('Advertised players: '+$d.advertised_players)}} catch {if($es){Write-Host 'Demonware stats: SIN RESPUESTA (N/D)' -ForegroundColor Red}else{Write-Host 'Demonware stats: NOT RESPONDING (N/A)' -ForegroundColor Red}}"
exit /b


:NETWORK_CONFIG_MENU
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                 CONFIGURACION DE RED) else (echo                 NETWORK CONFIGURATION)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo IP anunciada actualmente: %SERVER_IP%
    echo Red de Firewall: %CLIENT_NETWORK%
    echo Interfaz: %SERVER_INTERFACE%
    echo Perfil de Windows: %FIREWALL_PROFILE%
    echo.
    echo %C_YELLOW%Introduce la IPv4 local que quieres anunciar.%C_RESET%
    echo %C_YELLOW%La subnet se detectara automaticamente.%C_RESET%
    echo.
    set "SS_PROMPT=%C_YELLOW%IPv4 nueva (ENTER para volver): %C_RESET%"
) else (
    echo Currently advertised IP: %SERVER_IP%
    echo Firewall network: %CLIENT_NETWORK%
    echo Interface: %SERVER_INTERFACE%
    echo Windows profile: %FIREWALL_PROFILE%
    echo.
    echo %C_YELLOW%Enter the local IPv4 address you want to advertise.%C_RESET%
    echo %C_YELLOW%The subnet will be detected automatically.%C_RESET%
    echo.
    set "SS_PROMPT=%C_YELLOW%New IPv4 (ENTER to return): %C_RESET%"
)
set "SS_NEW_IP="
set /p "SS_NEW_IP=%SS_PROMPT%"
if not defined SS_NEW_IP if not defined SERVER_IP goto NETWORK_CONFIG_MENU
if not defined SS_NEW_IP goto MENU

set "SS_INPUT_IP=%SS_NEW_IP%"
set "SS_DETECTED_IP="
set "SS_DETECTED_NETWORK="
set "SS_DETECTED_INTERFACE="
set "SS_DETECTED_PROFILE="

for /f "tokens=1,2,3,4 delims=|" %%A in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $entry=Get-NetIPAddress -AddressFamily IPv4 -IPAddress $env:SS_INPUT_IP -ErrorAction Stop | Where-Object { $_.AddressState -eq 'Preferred' } | Select-Object -First 1; if(-not $entry){ exit 2 }; $netProfile=Get-NetConnectionProfile -InterfaceIndex $entry.InterfaceIndex -ErrorAction Stop | Select-Object -First 1; if(-not $netProfile){ exit 3 }; $fwProfile=switch ($netProfile.NetworkCategory) { 'DomainAuthenticated' { 'Domain' } 'Private' { 'Private' } 'Public' { 'Public' } default { $null } }; if(-not $fwProfile){ exit 3 }; $bytes=$entry.IPAddress -split '\.'; $prefix=[int]$entry.PrefixLength; $network=@(); for($i=0;$i -lt 4;$i++){ $bits=[Math]::Min(8,[Math]::Max(0,$prefix-$i*8)); if($bits -eq 0){$mask=0}else{$mask=256-[int][Math]::Pow(2,8-$bits)}; $network += ([int]$bytes[$i] -band $mask) }; [Console]::WriteLine($entry.IPAddress+'|'+($network -join '.')+'/'+$prefix+'|'+$entry.InterfaceAlias+'|'+$fwProfile) } catch { exit 1 }" 2^>NUL') do (
    set "SS_DETECTED_IP=%%A"
    set "SS_DETECTED_NETWORK=%%B"
    set "SS_DETECTED_INTERFACE=%%C"
    set "SS_DETECTED_PROFILE=%%D"
)

if not defined SS_DETECTED_IP (
    echo.
    if /i "%LANG%"=="ES" (
        echo %C_RED%ERROR: No se pudo detectar la IPv4, interfaz o perfil de red.%C_RESET%
        echo %C_YELLOW%Comprueba la IPv4 y que Windows tenga un perfil asignado a esa interfaz.%C_RESET%
    ) else (
        echo %C_RED%ERROR: That IPv4 is not assigned to an active interface in Preferred state.%C_RESET%
        echo %C_YELLOW%Check the IPv4 and ensure Windows has a network profile for that interface.%C_RESET%
    )
    pause
    goto NETWORK_CONFIG_MENU
)

set "SERVER_IP=%SS_DETECTED_IP%"
set "CLIENT_NETWORK=%SS_DETECTED_NETWORK%"
set "SERVER_INTERFACE=%SS_DETECTED_INTERFACE%"
set "FIREWALL_PROFILE=%SS_DETECTED_PROFILE%"

set "SS_SAVE_IP=%SERVER_IP%"
set "SS_SAVE_NETWORK=%CLIENT_NETWORK%"
set "SS_SAVE_INTERFACE=%SERVER_INTERFACE%"
set "SS_SAVE_PROFILE=%FIREWALL_PROFILE%"
set "SS_SAVE_PATH=%NETWORK_CONFIG%"

rem Write the INI with native CMD redirection to guarantee four separate lines.
> "%NETWORK_CONFIG%" echo SERVER_IP=%SERVER_IP%
>> "%NETWORK_CONFIG%" echo CLIENT_NETWORK=%CLIENT_NETWORK%
>> "%NETWORK_CONFIG%" echo SERVER_INTERFACE=%SERVER_INTERFACE%
>> "%NETWORK_CONFIG%" echo FIREWALL_PROFILE=%FIREWALL_PROFILE%

if errorlevel 1 (
    echo %C_RED%ERROR: Could not save network configuration.%C_RESET%
    pause
    if "%WIZARD_MODE%"=="1" goto NETWORK_CONFIG_MENU
    goto MENU
)

echo.
if /i "%LANG%"=="ES" (
    echo %C_GREEN%Configuracion guardada correctamente.%C_RESET%
    echo IP anunciada: %SERVER_IP%
    echo Red calculada: %CLIENT_NETWORK%
    echo Interfaz: %SERVER_INTERFACE%
    echo Perfil de Firewall: %FIREWALL_PROFILE%
    echo.
    echo %C_YELLOW%Si ya habias creado reglas de Firewall, debes recrearlas.%C_RESET%
) else (
    echo %C_GREEN%Configuration saved successfully.%C_RESET%
    echo Advertised IP: %SERVER_IP%
    echo Detected network: %CLIENT_NETWORK%
    echo Interface: %SERVER_INTERFACE%
    echo Firewall profile: %FIREWALL_PROFILE%
    echo.
    echo %C_YELLOW%If Firewall rules already exist, recreate them.%C_RESET%
)
pause
if "%WIZARD_MODE%"=="1" goto WIZARD_FIREWALL
goto MENU

:WIZARD_FIREWALL
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo              CONFIGURACION DEL FIREWALL) else (echo                 FIREWALL SETUP)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo SanctuaryServer necesita permitir conexiones entrantes
    echo para que los jugadores puedan conectarse.
    echo.
    echo Puede crear reglas automaticamente, limitadas a la red
    echo de jugadores configurada y al perfil de Windows detectado.
    echo.
    echo Esto modifica solamente el Firewall de Windows.
    echo No modifica el router ni abre puertos en Internet.
    echo.
    choice /c SN /n /m "Configurar el Firewall automaticamente? [S/N]: "
) else (
    echo SanctuaryServer needs inbound connections to be allowed
    echo so players can connect.
    echo.
    echo It can create rules automatically, restricted to the
    echo configured player network and detected Windows profile.
    echo.
    echo This changes Windows Firewall only.
    echo It does not modify your router or open Internet ports.
    echo.
    choice /c YN /n /m "Configure Windows Firewall automatically? [Y/N]: "
)
if errorlevel 2 goto WIZARD_FW_SKIPPED

set "BAT_PATH=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $p=Start-Process -FilePath $env:BAT_PATH -Verb RunAs -ArgumentList '/firewall-admin %LANG%' -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } catch { $e=$_.Exception; while($e.InnerException){$e=$e.InnerException}; if($e -is [System.ComponentModel.Win32Exception] -and $e.NativeErrorCode -eq 1223){exit 2}; exit 1 }"

if errorlevel 2 goto WIZARD_FW_CANCELLED
if errorlevel 1 goto WIZARD_FW_FAILED

set "WIZARD_FIREWALL_STATUS=Rules created; verify in Network Checker"
if /i "%LANG%"=="ES" set "WIZARD_FIREWALL_STATUS=Reglas creadas; verificar en Comprobador de red"
goto WIZARD_COMPLETE

:WIZARD_FW_SKIPPED
set "WIZARD_FIREWALL_STATUS=Not configured - skipped by user"
if /i "%LANG%"=="ES" set "WIZARD_FIREWALL_STATUS=No configurado - omitido por el usuario"
goto WIZARD_COMPLETE

:WIZARD_FW_CANCELLED
set "WIZARD_FIREWALL_STATUS=Not configured - authorization cancelled"
if /i "%LANG%"=="ES" set "WIZARD_FIREWALL_STATUS=No configurado - autorizacion cancelada"
goto WIZARD_COMPLETE

:WIZARD_FW_FAILED
set "WIZARD_FIREWALL_STATUS=Not configured - firewall setup error"
if /i "%LANG%"=="ES" set "WIZARD_FIREWALL_STATUS=No configurado - error al aplicar las reglas"
goto WIZARD_COMPLETE

:WIZARD_COMPLETE
cls
if /i "%LANG%"=="ES" goto WIZARD_COMPLETE_ES
goto WIZARD_COMPLETE_EN

:WIZARD_COMPLETE_ES
echo ============================================================
echo          CONFIGURACION DE RED COMPLETADA
echo ============================================================
echo.
echo IP del servidor: %SERVER_IP%
echo Red de jugadores: %CLIENT_NETWORK%
echo Interfaz: %SERVER_INTERFACE%
echo Perfil de Windows: %FIREWALL_PROFILE%
echo Firewall: %WIZARD_FIREWALL_STATUS%
echo.
echo Para iniciar, vuelve al menu principal y selecciona:
echo %C_GREEN%1. Iniciar servidor%C_RESET%
echo.
echo Puedes cambiar la red o configurar el Firewall mas tarde
echo desde el menu principal y Ajustes avanzados.
goto WIZARD_COMPLETE_END

:WIZARD_COMPLETE_EN
echo ============================================================
echo                 NETWORK SETUP COMPLETE
echo ============================================================
echo.
echo Server IP: %SERVER_IP%
echo Player network: %CLIENT_NETWORK%
echo Interface: %SERVER_INTERFACE%
echo Windows profile: %FIREWALL_PROFILE%
echo Firewall: %WIZARD_FIREWALL_STATUS%
echo.
echo To start, return to the main menu and select:
echo %C_GREEN%1. Start server%C_RESET%
echo.
echo You can change network settings or configure the Firewall
echo later from the main menu and Advanced Settings.

:WIZARD_COMPLETE_END
echo.
pause
set "WIZARD_MODE=0"
goto MENU
:NETWORK_CHECK
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo              COMPATIBILIDAD DE RED ONLINE) else (echo                ONLINE NETWORK COMPATIBILITY)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo IP anunciada por Demonware: %SERVER_IP%
    echo Red de jugadores para Firewall: %CLIENT_NETWORK%
    echo.
    echo Comprobaciones locales:
) else (
    echo Demonware advertised IP: %SERVER_IP%
    echo Client network for Firewall: %CLIENT_NETWORK%
    echo.
    echo Local checks:
)
set "SS_SERVER_IP=%SERVER_IP%"
set "SS_CLIENT_NETWORK=%CLIENT_NETWORK%"
set "SS_FW_PROFILE=%FIREWALL_PROFILE%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Continue'; $ip=$env:SS_SERVER_IP; $net=$env:SS_CLIENT_NETWORK; $parsed=$null; $validIp=[System.Net.IPAddress]::TryParse($ip,[ref]$parsed) -and $parsed.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork; if($validIp){Write-Host '[PASS] SERVER_IP is valid IPv4.' -ForegroundColor Green}else{Write-Host '[FAIL] SERVER_IP is not valid IPv4.' -ForegroundColor Red}; $local=$false; if($validIp){$local=[bool](Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -eq $ip -and $_.AddressState -eq 'Preferred'}); if($local){Write-Host '[PASS] SERVER_IP belongs to an active local interface.' -ForegroundColor Green}else{Write-Host '[FAIL] SERVER_IP is not assigned to an active local interface. Select the VPN interface IPv4 used by players.' -ForegroundColor Red}}; $parts=$net -split '/'; $netok=$false; if($parts.Count -eq 2){$nip=$null;$prefix=0;$netok=([System.Net.IPAddress]::TryParse($parts[0],[ref]$nip) -and $nip.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and [int]::TryParse($parts[1],[ref]$prefix) -and $prefix -ge 0 -and $prefix -le 32)}; if($netok){Write-Host '[PASS] CLIENT_NETWORK has valid IPv4 CIDR syntax.' -ForegroundColor Green}else{Write-Host '[FAIL] CLIENT_NETWORK must use IPv4 CIDR, e.g. 10.10.10.0/24.' -ForegroundColor Red}; $rules=Get-NetFirewallRule -Name 'SanctuaryServerV3_TCP','SanctuaryServerV3_UDP' -ErrorAction SilentlyContinue | Where-Object {$_.Enabled -eq 'True' -and $_.Direction -eq 'Inbound' -and $_.Action -eq 'Allow'}; if(@($rules).Count -ge 2){Write-Host '[INFO] SanctuaryServer firewall rules exist and are enabled.' -ForegroundColor White}else{Write-Host '[WARN] SanctuaryServer firewall rules are missing or disabled. Use automatic firewall setup.' -ForegroundColor Yellow}; try{$h=Invoke-RestMethod -Uri 'http://127.0.0.1:31316/healthz' -TimeoutSec 2; if($h.ready -eq $true){Write-Host '[PASS] Demonware local health check is ready.' -ForegroundColor Green}else{Write-Host '[WARN] Demonware answered but is not ready.' -ForegroundColor Yellow}}catch{Write-Host '[INFO] Demonware health check is unavailable (server may be stopped).' -ForegroundColor White}; Write-Host ''; Write-Host 'LIMITATION: These checks validate local configuration only.'; Write-Host 'They cannot confirm SanctuaryPort/game IP-range acceptance or remote NAT/UDP connectivity.'; if(-not $validIp -or -not $local -or -not $netok){exit 2}else{exit 0}"
echo.
if /i "%LANG%"=="ES" (
    echo Si falla SERVER_IP: elige la IPv4 de la interfaz VPN que usaran
    echo los jugadores y vuelve a ejecutar esta comprobacion.
    echo Si falla CLIENT_NETWORK: corrige la red CIDR configurada.
    echo Si faltan reglas: usa Configurar firewall automaticamente.
    echo Si los servicios no responden: inicia el servidor y revisa logs.
    echo.
    echo Ninguna comprobacion local puede garantizar compatibilidad
    echo del juego ni conectividad NAT/UDP desde equipos remotos.
) else (
    echo If SERVER_IP fails: select the VPN interface IPv4 that players
    echo will use, then run this check again.
    echo If CLIENT_NETWORK fails: correct the configured CIDR network.
    echo If rules are missing: use automatic firewall setup.
    echo If services do not respond: start the server and inspect logs.
    echo.
    echo Local checks cannot guarantee game compatibility or remote
    echo NAT/UDP connectivity.
)
echo.
pause
goto MENU

:FIREWALL
if not defined SERVER_IP (
    echo %C_RED%ERROR: Configure the server IP and network first.%C_RESET%
    pause
    goto NETWORK_CONFIG_MENU
)
if not defined CLIENT_NETWORK (
    echo %C_RED%ERROR: Configure the firewall network first.%C_RESET%
    pause
    goto NETWORK_CONFIG_MENU
)

rem Refresh the displayed Windows firewall profile from the live SERVER_IP interface.
set "SS_SERVER_IP=%SERVER_IP%"
set "SS_DETECTED_PROFILE="
for /f %%A in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $a=Get-NetIPAddress -AddressFamily IPv4 -IPAddress $env:SS_SERVER_IP -ErrorAction Stop | Where-Object { $_.AddressState -eq 'Preferred' } | Select-Object -First 1; if(-not $a){exit 2}; $c=(Get-NetConnectionProfile -InterfaceIndex $a.InterfaceIndex -ErrorAction Stop | Select-Object -First 1).NetworkCategory; switch($c){ 'DomainAuthenticated' { 'Domain' } 'Private' { 'Private' } 'Public' { 'Public' } default { exit 3 } } } catch { exit 4 }" 2^>NUL') do set "SS_DETECTED_PROFILE=%%A"
if not defined SS_DETECTED_PROFILE (
    echo %C_RED%ERROR: No se pudo detectar el perfil de Windows de SERVER_IP.%C_RESET%
    echo %C_YELLOW%No se modificaron las reglas del Firewall.%C_RESET%
    pause
    goto MENU
)
set "FIREWALL_PROFILE=%SS_DETECTED_PROFILE%"

cls
echo ============================================================
if /i "%LANG%"=="ES" (echo              CONFIGURACION DEL FIREWALL) else (echo               AUTOMATIC FIREWALL CONFIGURATION)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo %C_YELLOW%Se crearan excepciones entrantes para:%C_RESET%
    echo TCP: %TCP_PORTS%
    echo UDP: %UDP_PORTS%
    echo %C_YELLOW%Red remota: %CLIENT_NETWORK%%C_RESET%
    echo %C_YELLOW%Interfaz: %SERVER_INTERFACE%%C_RESET%
    echo %C_YELLOW%Perfil detectado: %FIREWALL_PROFILE%%C_RESET%
    echo.
    choice /c SN /n /m "Continuar? [S/N]: "
) else (
    echo %C_YELLOW%Inbound allow rules will be created for:%C_RESET%
    echo TCP: %TCP_PORTS%
    echo UDP: %UDP_PORTS%
    echo %C_YELLOW%Remote network: %CLIENT_NETWORK%%C_RESET%
    echo %C_YELLOW%Interface: %SERVER_INTERFACE%%C_RESET%
    echo %C_YELLOW%Detected profile: %FIREWALL_PROFILE%%C_RESET%
    echo.
    choice /c YN /n /m "Continue? [Y/N]: "
)
if errorlevel 2 goto MENU
set "BAT_PATH=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:BAT_PATH -Verb RunAs -ArgumentList '/firewall-admin %LANG%'"
goto MENU

:FIREWALL_ADMIN
rem Re-detect the interface and profile after elevation; saved InterfaceIndex values are not trusted.
set "SS_SERVER_IP=%SERVER_IP%"
set "SS_CLIENT_NETWORK=%CLIENT_NETWORK%"
set "SS_TCP_NAME=%FW_TCP_NAME%"
set "SS_UDP_NAME=%FW_UDP_NAME%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $ip=$env:SS_SERVER_IP; $entry=Get-NetIPAddress -AddressFamily IPv4 -IPAddress $ip -ErrorAction Stop | Where-Object { $_.AddressState -eq 'Preferred' } | Select-Object -First 1; if(-not $entry){ throw 'SERVER_IP is not assigned to an active interface.' }; $connection=Get-NetConnectionProfile -InterfaceIndex $entry.InterfaceIndex -ErrorAction Stop | Select-Object -First 1; if(-not $connection){ throw 'Windows network profile could not be detected.' }; $profile=switch($connection.NetworkCategory){ 'DomainAuthenticated' { 'Domain' } 'Private' { 'Private' } 'Public' { 'Public' } default { $null } }; if(-not $profile){ throw 'Unsupported or unavailable Windows network profile.' }; $n=$env:SS_CLIENT_NETWORK; $parts=$n -split '/'; $a=$null; $prefix=0; if($parts.Count -ne 2 -or -not [Net.IPAddress]::TryParse($parts[0],[ref]$a) -or $a.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or -not [int]::TryParse($parts[1],[ref]$prefix) -or $prefix -lt 0 -or $prefix -gt 32){ throw 'Invalid CLIENT_NETWORK IPv4 CIDR.' }; Get-NetFirewallRule -Name $env:SS_TCP_NAME,$env:SS_UDP_NAME -ErrorAction SilentlyContinue | Remove-NetFirewallRule; New-NetFirewallRule -Name $env:SS_TCP_NAME -DisplayName 'SanctuaryServerWindows - TCP' -Direction Inbound -Action Allow -Protocol TCP -LocalPort 3074,31313,31315,31316 -RemoteAddress $n -Profile $profile | Out-Null; New-NetFirewallRule -Name $env:SS_UDP_NAME -DisplayName 'SanctuaryServerWindows - UDP' -Direction Inbound -Action Allow -Protocol UDP -LocalPort 31317,31318 -RemoteAddress $n -Profile $profile | Out-Null; Write-Host ('Firewall rules created. Interface: '+$entry.InterfaceAlias+' | Profile: '+$profile+' | Remote network: '+$n) -ForegroundColor Green; exit 0 } catch { Write-Host ('FIREWALL ERROR: '+$_.Exception.Message) -ForegroundColor Red; exit 1 }"
set "SS_FW_EXIT=0"
if errorlevel 1 (
    set "SS_FW_EXIT=1"
    if /i "%LANG%"=="ES" (echo %C_RED%ERROR: No se pudieron crear las reglas. No se cambio el perfil de red de Windows.%C_RESET%) else (echo %C_RED%ERROR: Could not create rules. Windows network profile was not changed.%C_RESET%)
) else (
    if /i "%LANG%"=="ES" (echo %C_GREEN%Reglas de firewall creadas correctamente.%C_RESET%) else (echo %C_GREEN%Firewall rules created successfully.%C_RESET%)
)
pause
if /i "%~1"=="/firewall-admin" exit /b %SS_FW_EXIT%
goto MENU

:CONNECT_GUIDE
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                 CONECTAR SANCTUARYPORT) else (echo                  CONNECT SANCTUARYPORT)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo 1. Todos los jugadores deben poder conectarse al mismo servidor.
    echo    Todos deben utilizar la misma IP de servidor:
    echo    %C_YELLOW%%SERVER_IP%%C_RESET%
    echo.
    echo 2. En SanctuaryPort, abre la seccion GAME y activa:
    echo    Online play on a private server ^(experimental^).
    echo.
    echo 3. En Server, introduce la IP del servidor.
    echo    No agregues un puerto ni http://.
    echo.
    echo 4. Opcionalmente, configura tu Online name.
    echo    Luego pulsa PLAY para iniciar Diablo III.
    echo.
    echo 5. Una vez dentro del juego, los jugadores conectados
    echo    al servidor apareceran en tu lista de amigos.
    echo.
    echo 6. Desde el menu principal de Diablo III, selecciona
    echo    al amigo y pulsa Cuadrado, en Invitar amigos.
) else (
    echo 1. All players must be able to connect to the same server.
    echo    Everyone must use the same server IP:
    echo    %C_YELLOW%%SERVER_IP%%C_RESET%
    echo.
    echo 2. In SanctuaryPort, open the GAME section and enable:
    echo    Online play on a private server ^(experimental^).
    echo.
    echo 3. In Server, enter the server IP.
    echo    Do not add a port or http://.
    echo.
    echo 4. Optionally, configure your Online name.
    echo    Then press PLAY to launch Diablo III.
    echo.
    echo 5. Once inside the game, players connected to the
    echo    server will appear in your friends list.
    echo.
    echo 6. From the Diablo III main menu, select your friend
    echo    and press Square, using the Invite friends option.
)
echo.
pause
goto MENU

:HELP
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                       AYUDA Y FAQ) else (echo                       HELP AND FAQ)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo PROPOSITO
    echo SanctuaryServer proporciona los servicios PSN y Demonware
    echo necesarios para el modo online de Diablo III mediante SanctuaryPort.
    echo.
    echo RED Y CONECTIVIDAD
    echo Todos los jugadores deben poder alcanzar la IP del servidor.
    echo Puedes usar una LAN, ZeroTier, Radmin VPN u otra red enrutable.
    echo Una VPN no es obligatoria; SanctuaryServer no proporciona
    echo la conexion de red ni configura la VPN.
    echo Si usas una VPN, todos deben tener conectividad entre si
    echo mediante esa red o mediante rutas configuradas.
    echo.
    echo PRUEBAS Y COMPATIBILIDAD
    echo Se ha probado una partida entre dos equipos usando ZeroTier.
    echo Otras redes y configuraciones deben probarse por separado.
    echo Una IP valida y reglas de Firewall no garantizan por si solas
    echo que el juego acepte la conexion o que NAT/UDP funcione.
    echo.
    echo %C_YELLOW%SERVER_IP%C_RESET%
    echo Es la IPv4 local que Demonware anuncia a los jugadores.
    echo Debe pertenecer a una interfaz que los jugadores puedan alcanzar.
    echo No tiene que ser necesariamente una IP publica.
    echo.
    echo %C_YELLOW%CLIENT_NETWORK%C_RESET%
    echo Es la red de origen autorizada por Windows Firewall, en formato CIDR.
    echo Se calcula automaticamente al elegir SERVER_IP, usando la red
    echo de la interfaz seleccionada. Normalmente no necesitas modificarla.
    echo Usuarios avanzados pueden editar CLIENT_NETWORK en
    echo sanctuary-network.ini. Si la cambian, deben recrear las reglas
    echo del Firewall para que se aplique el nuevo valor.
    echo Una red incorrecta puede impedir que otros jugadores se conecten.
    echo.
    echo %C_YELLOW%FIREWALL Y PUERTOS%C_RESET%
    echo Las reglas afectan solamente al Firewall de Windows, no al router.
    echo Se limitan a CLIENT_NETWORK y al perfil de Windows detectado.
    echo No se abren puertos de forma general hacia Internet.
    echo TCP: 3074, 31313, 31315, 31316
    echo UDP: 31317, 31318
    echo.
    echo %C_YELLOW%COMPROBACIONES Y LIMITACIONES%C_RESET%
    echo El health check comprueba Demonware localmente, no la conexion remota.
    echo El Comprobador de red revisa la configuracion local, pero no puede
    echo garantizar conectividad desde otros equipos ni compatibilidad del juego.
    echo El Monitor en vivo consulta sesiones y salas mientras esta abierto.
) else (
    echo PURPOSE
    echo SanctuaryServer provides the PSN and Demonware services required
    echo for Diablo III online mode through SanctuaryPort.
    echo.
    echo NETWORK AND CONNECTIVITY
    echo All players must be able to reach the server IP.
    echo You can use a LAN, ZeroTier, Radmin VPN, or another routed network.
    echo A VPN is not mandatory; SanctuaryServer does not provide network
    echo connectivity or configure a VPN for you.
    echo If using a VPN, players need connectivity through that virtual
    echo network or through correctly configured routes.
    echo.
    echo TESTING AND COMPATIBILITY
    echo A two-computer game session has been tested using ZeroTier.
    echo Other networks and configurations must be tested separately.
    echo A valid IP and Firewall rules alone do not guarantee that the game
    echo accepts the connection or that NAT/UDP connectivity works.
    echo.
    echo %C_YELLOW%SERVER_IP%C_RESET%
    echo The local IPv4 address advertised by Demonware to players.
    echo It must belong to an interface that players can reach.
    echo It does not necessarily have to be a public IP.
    echo.
    echo %C_YELLOW%CLIENT_NETWORK%C_RESET%
    echo The source network allowed by Windows Firewall, in CIDR format.
    echo It is calculated automatically when SERVER_IP is selected, using
    echo the network of the chosen interface. Most users do not need to change it.
    echo Advanced users can edit CLIENT_NETWORK in
    echo sanctuary-network.ini. If changed, the Firewall rules must be
    echo recreated to apply the new value.
    echo An incorrect network may prevent other players from connecting.
    echo.
    echo %C_YELLOW%FIREWALL AND PORTS%C_RESET%
    echo Rules affect Windows Firewall only, not your router.
    echo They are restricted to CLIENT_NETWORK and the detected Windows profile.
    echo Ports are not opened generally to the Internet.
    echo TCP: 3074, 31313, 31315, 31316
    echo UDP: 31317, 31318
    echo.
    echo %C_YELLOW%CHECKS AND LIMITATIONS%C_RESET%
    echo The health check validates Demonware locally, not remote connectivity.
    echo Network Checker reviews local settings but cannot guarantee connectivity
    echo from other computers or compatibility with the game.
    echo Live Monitor queries sessions and rooms while it is open.
)
echo.
pause
goto MENU

:LANGUAGE
cls
echo ============================================================
echo                       LANGUAGE / IDIOMA
echo ============================================================
echo.
echo   1. English
echo   2. Espanol
echo.
choice /c 12 /n /m "Select / Seleccionar: "
if errorlevel 2 set "LANG=ES"
if errorlevel 1 if not errorlevel 2 set "LANG=EN"
goto MENU

:ADVANCED
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                    AJUSTES AVANZADOS) else (echo                    ADVANCED SETTINGS)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo   %C_YELLOW%1. Configurar firewall automaticamente%C_RESET%
    echo   2. Ver notas de configuracion avanzada
    echo   3. Ejecutar asistente de red nuevamente
    echo   0. Volver
    choice /c 1230 /n /m "Selecciona una opcion: "
) else (
    echo   %C_YELLOW%1. Configure firewall automatically%C_RESET%
    echo   2. View advanced configuration notes
    echo   3. Run network setup wizard again
    echo   0. Back
    choice /c 1230 /n /m "Select an option: "
)
if errorlevel 4 goto MENU
if errorlevel 3 goto NETWORK_CONFIG_MENU
if errorlevel 2 goto ADVANCED_INFO
if errorlevel 1 goto FIREWALL

goto MENU

:ADVANCED_INFO
cls
echo ============================================================
if /i "%LANG%"=="ES" (echo                 NOTAS AVANZADAS) else (echo                 ADVANCED NOTES)
echo ============================================================
echo.
if /i "%LANG%"=="ES" (
    echo %C_YELLOW%SERVER_IP y CLIENT_NETWORK%C_RESET% se detectan al configurar
    echo la IP del servidor y se guardan en sanctuary-network.ini.
    echo.
    echo %C_YELLOW%Perfil del Firewall%C_RESET% se detecta desde la interfaz que
    echo posee SERVER_IP. Se admiten perfiles Private, Public y Domain.
    echo No se cambia el perfil de Windows ni se utiliza el perfil Any.
    echo Las reglas entrantes se limitan a CLIENT_NETWORK.
    echo.
    echo Si cambias la IP o la red, vuelve a configurar las reglas del Firewall
    echo para que coincidan con la nueva configuracion.
) else (
    echo %C_YELLOW%SERVER_IP and CLIENT_NETWORK%C_RESET% are detected when you
    echo configure the server IP and saved in sanctuary-network.ini.
    echo.
    echo %C_YELLOW%The Firewall profile%C_RESET% is detected from the interface
    echo that owns SERVER_IP. Private, Public and Domain profiles are supported.
    echo The Windows profile is never changed and profile Any is not used.
    echo Inbound rules are restricted to CLIENT_NETWORK.
    echo.
    echo If you change the IP or network, recreate the Firewall rules
    echo so they match the new configuration.
)
echo.
pause
goto MENU

:END
endlocal
exit /b
