$ports = 8080, 8081, 5005, 5006

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

foreach ($port in $ports) {
    $pids = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
            Select-Object -ExpandProperty OwningProcess -Unique

    if (-not $pids) {
        Write-Host "Port ${port}: nothing listening"
        continue
    }

    foreach ($procId in $pids) {
        $name = (Get-Process -Id $procId -ErrorAction SilentlyContinue).ProcessName
        try {
            Stop-Process -Id $procId -Force -ErrorAction Stop
            Write-Host "Port ${port}: killed PID $procId ($name)"
        } catch {
            Write-Host "Port ${port}: could not kill PID $procId ($name): $($_.Exception.Message)"
        }
    }
}

Read-Host "Press Enter to exit"