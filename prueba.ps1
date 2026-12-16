# ==========================================
# SCRIPT DE PRUEBA - MeshCentral
# ==========================================

$equipo = $env:COMPUTERNAME
$usuario = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$fecha = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Recopilar información
$datos = [PSCustomObject]@{
    Equipo       = $equipo
    Usuario      = $usuario
    Fecha        = $fecha
    Sistema      = (Get-CimInstance Win32_OperatingSystem).Caption
    Version      = (Get-CimInstance Win32_OperatingSystem).Version
    UptimeHoras  = [math]::Round(((Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime).TotalHours, 2)
    DiscoLibreGB = [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2)
}

# Mostrar resultado JSON
$datos | ConvertTo-Json -Depth 3
