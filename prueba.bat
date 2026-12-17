
@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "EQUIPO=%COMPUTERNAME%"
set "USUARIO=%USERDOMAIN%\%USERNAME%"
set "FECHA=%DATE%"
set "HORA=%TIME%"
set "WINDOWS="
set "ARRANQUE="
set "DISCOS="

echo [CONTROL] Usuario de ejecucion:
whoami
echo [CONTROL] SID:
whoami /user

for /f "tokens=*" %%A in ('ver') do set "WINDOWS=%%A"

for /f "tokens=2 delims==" %%A in ('wmic os get LastBootUpTime /value 2^>nul') do set "ARRANQUE=%%A"

for /f "skip=1 tokens=2,3,4 delims=," %%A in ('wmic logicaldisk get DeviceID^,FreeSpace^,Size /format:csv 2^>nul') do (
    if not "%%A"=="" (
        if defined DISCOS (set "DISCOS=!DISCOS!,") 
        set "DISCOS=!DISCOS!{"Unidad":"%%A","LibreBytes":"%%B","TotalBytes":"%%C"}"
    )
)

echo {
echo   "Equipo": "%EQUIPO%",
echo   "Usuario": "%USUARIO%",
echo   "Fecha": "%FECHA%",
echo   "Hora": "%HORA%",
echo   "Windows": "!WINDOWS!",
echo   "UltimoArranque": "!ARRANQUE!",
echo   "Discos": [!DISCOS!]
echo }

endlocal
