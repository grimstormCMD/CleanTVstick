<#
  Ångrar rensningen: slår på de paket som stängts av på TV-stickan.
  Inget av paketen var avstängt före rensningen (avläst 2026-12-29).

  Slå på alla tio:
      powershell -ExecutionPolicy Bypass -File .\angra.ps1 -Ip 192.168.1.50
  Slå på bara vissa (kommatecken mellan):
      powershell -ExecutionPolicy Bypass -File .\angra.ps1 -Ip 192.168.1.50 -Paket com.mitv.tvhome.atv,com.android.printspooler
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Port = 5555,
    [string[]]$Paket
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$alla = @(
    # Omgång 1
    'com.miui.tv.analytics'
    'com.xiaomi.statistic'
    'com.google.android.feedback'
    'com.google.android.play.games'
    'com.android.printspooler'
    'com.google.android.syncadapters.calendar'
    # Omgång 2
    'com.mitv.tvhome.atv'
    'com.mitv.tvhome.michannel'
    'com.mitv.tvhome.mitvplus'
    'com.mitv.tvhome.oemtab'
)

# Med -File kommer en kommaseparerad lista in som en enda text, så dela upp den
$valda = @($Paket | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($valda.Count -eq 0) { $valda = $alla }
$okanda = @($valda | Where-Object { $alla -notcontains $_ })
if ($okanda.Count -gt 0) {
    Write-Host "Ingår inte i rensningen: $($okanda -join ', ')" -ForegroundColor Red
    exit 1
}

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host 'ADB saknas. Öppna ett nytt PowerShell-fönster, eller installera med:  winget install Google.PlatformTools' -ForegroundColor Yellow
    exit 1
}

$target = "${Ip}:${Port}"
$pattern = '^' + [regex]::Escape($target) + '\s+(\S+)'
$state = ''
Write-Host "Ansluter till $target ..."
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
    Write-Host "Ingen godkänd anslutning till stickan (status: '$state'). Inget har ändrats." -ForegroundColor Red
    exit 1
}

foreach ($p in $valda) {
    Write-Host "Slår på $p"
    & adb -s $target shell "pm enable --user 0 $p" | Out-Host
}

# Kontrollera mot stickan i stället för att lita på svaren ovan
$avstangda = @(& adb -s $target shell 'pm list packages --user 0 -d')
$kod1 = $LASTEXITCODE
$aktiva = @(& adb -s $target shell 'pm list packages --user 0 -e')
$kod2 = $LASTEXITCODE
if ($kod1 -ne 0 -or $kod2 -ne 0) {
    Write-Host 'Kontrollen gick inte att läsa. Resultatet är okänt, kör skriptet igen.' -ForegroundColor Red
    exit 2
}
$avstangda = @($avstangda | ForEach-Object { $_.Trim() })
$aktiva = @($aktiva | ForEach-Object { $_.Trim() })
$misslyckade = @($valda | Where-Object { $avstangda -contains "package:$_" -or $aktiva -notcontains "package:$_" })

if ($misslyckade.Count -gt 0) {
    Write-Host "Misslyckades: $($misslyckade -join ', ')" -ForegroundColor Red
    exit 2
}
Write-Host "Klart. $($valda.Count) paket är påslagna. Vänta minst 30 sekunder och starta sedan om stickan." -ForegroundColor Green
exit 0
