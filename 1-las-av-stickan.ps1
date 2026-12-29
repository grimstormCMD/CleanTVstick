<#
  Läser av en Xiaomi TV Stick 4K via ADB över wifi.
  Endast läsning: inget avinstalleras, stängs av eller ändras på stickan.

  Exempel:
    USB-felsökning (port 5555):
      .\1-las-av-stickan.ps1 -Ip 192.168.1.50
    Trådlös felsökning (portarna visas på TV:n):
      .\1-las-av-stickan.ps1 -Ip 192.168.1.50 -PairPort 37123 -Port 41234

  Om Windows blockerar skriptet:
      powershell -ExecutionPolicy Bypass -File .\1-las-av-stickan.ps1 -Ip 192.168.1.50
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Port = 5555,
    [int]$PairPort = 0
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host 'ADB saknas. Installera med:  winget install Google.PlatformTools' -ForegroundColor Yellow
    Write-Host 'Öppna sedan ett nytt PowerShell-fönster och kör skriptet igen.'
    exit 1
}

$target = "${Ip}:${Port}"

# Parkoppling behövs bara om stickan visar en parkopplingskod
if ($PairPort -gt 0) {
    if (-not $PSBoundParameters.ContainsKey('Port')) {
        Write-Host 'Ange även -Port. Den står under "IP-adress och port" i trådlös felsökning och är inte samma som parkopplingsporten.' -ForegroundColor Red
        exit 1
    }
    $code = Read-Host 'Parkopplingskod som visas på TV:n'
    & adb pair "${Ip}:${PairPort}" $code
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Parkopplingen misslyckades. Ta fram en ny kod på TV:n och försök igen.' -ForegroundColor Red
        exit 1
    }
}

Write-Host "Ansluter till $target ..."
Write-Host 'Godkänn anslutningen på TV:n om en fråga visas.'

# Vänta på godkännande. Anslut igen om stickan inte syns alls.
$pattern = '^' + [regex]::Escape($target) + '\s+(\S+)'
$state = ''
foreach ($i in 1..30) {
    $state = ''
    foreach ($line in (& adb devices)) {
        if ($line -match $pattern) { $state = $Matches[1] }
    }
    if ($state -eq 'device') { break }
    if ($state -ne 'unauthorized') { & adb connect $target | Out-Host }
    Start-Sleep -Seconds 2
}
if ($state -ne 'device') {
    if ($state -eq 'unauthorized') {
        Write-Host 'Stickan svarar, men anslutningen är inte godkänd på TV:n.' -ForegroundColor Red
    } else {
        Write-Host 'Ingen kontakt. Kontrollera IP, port och att felsökning är påslagen.' -ForegroundColor Red
    }
    exit 1
}

$outDir = Join-Path $PSScriptRoot ('avlasning-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $outDir -ErrorAction Stop | Out-Null

# Filnamn -> kommando på stickan. Alla kommandon är rena läsningar.
$reads = [ordered]@{
    'modell.txt'           = 'getprop ro.product.model; getprop ro.product.device; getprop ro.build.version.release; getprop ro.build.version.security_patch; getprop ro.build.display.id'
    'paket-system.txt'     = 'pm list packages -s'
    'paket-egna.txt'       = 'pm list packages -3'
    'paket-avstangda.txt'  = 'pm list packages -d'
    'paket-versioner.txt'  = 'pm list packages --show-versioncode'
    'startskarm.txt'       = 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME'
    'startskarmar-alla.txt' = 'cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME'
    'tangentbord.txt'      = 'settings get secure default_input_method'
    'minne.txt'            = 'dumpsys meminfo'
    'lagring.txt'          = 'df -h /data'
    'animationer.txt'      = 'settings get global window_animation_scale; settings get global transition_animation_scale; settings get global animator_duration_scale'
}
# Dessa får vara tomma utan att det är ett fel
$mayBeEmpty = 'paket-egna.txt', 'paket-avstangda.txt'

$failed = @()
foreach ($name in $reads.Keys) {
    Write-Host "  Läser $name"
    $result = @(& adb -s $target shell $reads[$name])
    $exitCode = $LASTEXITCODE
    $result | Out-File -FilePath (Join-Path $outDir $name) -Encoding utf8
    $isEmpty = -not ($result -join '').Trim()
    if ($exitCode -ne 0 -or ($isEmpty -and $mayBeEmpty -notcontains $name)) {
        Write-Host "    Misslyckades (felkod $exitCode)" -ForegroundColor Yellow
        $failed += $name
    }
}

& adb disconnect $target | Out-Null

if ($failed.Count -gt 0) {
    Write-Host "Ofullständig avläsning. Misslyckades: $($failed -join ', ')" -ForegroundColor Yellow
    Write-Host "Det som gick att läsa ligger i $outDir"
    exit 2
}
Write-Host "Klart. Resultatet ligger i $outDir" -ForegroundColor Green
exit 0
