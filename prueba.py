import os
import json
import socket
import getpass
import platform
import subprocess
from datetime import datetime

def ejecutar(comando):
    try:
        return subprocess.check_output(comando, shell=True, text=True, stderr=subprocess.DEVNULL).strip()
    except Exception:
        return ""

try:
    equipo = socket.gethostname()
    usuario = ejecutar("whoami") or getpass.getuser()
    fecha = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    sistema = platform.system()
    version = platform.version()

    uptime_segundos = float(ejecutar("powershell -NoProfile -Command \"(Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToFileTimeUtc()\"") or 0)
    if uptime_segundos:
        import time
        import datetime as dt
        arranque = dt.datetime.fromtimestamp(uptime_segundos / 10000000 - 11644473600)
        uptime_horas = round((dt.datetime.now() - arranque).total_seconds() / 3600, 2)
    else:
        uptime_horas = None

    disco = os.statvfs("C:\\") if hasattr(os, "statvfs") else None

    if disco:
        disco_libre = round(disco.f_bavail * disco.f_frsize / (1024 ** 3), 2)
    else:
        salida = ejecutar('cmd /c "wmic logicaldisk where DeviceID=\'C:\' get FreeSpace /value"')
        libre = next((x.split("=")[1] for x in salida.splitlines() if x.startswith("FreeSpace=")), "0")
        disco_libre = round(int(libre) / (1024 ** 3), 2) if libre.isdigit() else None

    datos = {
        "Equipo": equipo,
        "Usuario": usuario,
        "Fecha": fecha,
        "Sistema": ejecutar('powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Caption"'),
        "Version": platform.version(),
        "UptimeHoras": uptime_horas,
        "DiscoLibreGB": disco_libre
    }

    print(json.dumps(datos, indent=4, ensure_ascii=False))

except Exception as e:
    print(json.dumps({"Error": str(e)}, ensure_ascii=False))
