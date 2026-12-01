#Requires -Version 5.1
# Add monitor allowlists/probes without replacing existing Race Operations configuration.
# Only run AFTER the matching reviewed server, cloud-agent, DVR-agent and web code is deployed.
[CmdletBinding()]param([switch]$Apply)
$ErrorActionPreference='Stop'
$root='C:\ProgramData\RaceOperations'
$serverFile=Join-Path $root 'config\server.json'
$cloudFile=Join-Path $root 'config\cloud-agent.json'
foreach($p in @($serverFile,$cloudFile,(Join-Path $root 'agent.py'),(Join-Path $root 'web\app.js'))){
 if(-not(Test-Path -LiteralPath $p)){throw "Missing Race Operations installation file: $p"}
}
$agentCode=Get-Content (Join-Path $root 'agent.py') -Raw
$uiCode=Get-Content (Join-Path $root 'web\app.js') -Raw
if($agentCode -notmatch 'sponsor-obs-link' -or $uiCode -notmatch 'weed-obs-link'){
 throw 'Reviewed graphics-monitor code not deployed. Do not add probes to an older dashboard.'
}
$server=Get-Content $serverFile -Raw|ConvertFrom-Json
$cloud=Get-Content $cloudFile -Raw|ConvertFrom-Json
$cloudHost=@($server.hosts|Where-Object id -eq 'cloud')
$dvrHost=@($server.hosts|Where-Object id -eq 'dvr')
if($cloudHost.Count -ne 1 -or $dvrHost.Count -ne 1 -or $cloud.hostId -ne 'cloud'){
 throw 'Unexpected Race Operations host inventory. No files changed.'
}
$items=@(
 @{id='sponsor-cloud';url='http://127.0.0.1:8808/health'},
 @{id='sponsor-obs-link';url='http://127.0.0.1:8808/health'},
 @{id='weed-cloud';url='http://127.0.0.1:8820/health'},
 @{id='weed-obs-link';url='http://127.0.0.1:8820/health'}
)
foreach($item in $items){
 if(-not @($cloudHost[0].components|Where-Object id -eq $item.id).Count){
  $cloudHost[0].components=@($cloudHost[0].components)+@([pscustomobject]@{id=$item.id;enabled=$true})
 }
 if(-not @($cloud.components|Where-Object id -eq $item.id).Count){
  $cloud.components=@($cloud.components)+@([pscustomobject]@{id=$item.id;enabled=$true;probe='http';url=$item.url;requireOk=$true})
 }
}
if(-not @($dvrHost[0].components|Where-Object id -eq 'sponsor-overlay').Count){
 $dvrHost[0].components=@($dvrHost[0].components)+@([pscustomobject]@{id='sponsor-overlay';enabled=$true})
}
Write-Host 'Proposed cloud monitors: SponsorDeck relay, SponsorDeck agent link, WEED relay, WEED agent/OBS link'
Write-Host 'Proposed OBS/DVR monitor: SponsorDeck local overlay and relay connection'
if(-not $Apply){Write-Host 'PREVIEW ONLY. No changes applied. Pass -Apply after reviewing the code and backups.';return}
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Administrator required'}
$backup=Join-Path $root ('backups\broadcast-monitor-'+(Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $backup -Force|Out-Null
Copy-Item $serverFile,$cloudFile -Destination $backup
try{
 $encoding=New-Object System.Text.UTF8Encoding($false)
 [IO.File]::WriteAllText($serverFile,($server|ConvertTo-Json -Depth 40),$encoding)
 [IO.File]::WriteAllText($cloudFile,($cloud|ConvertTo-Json -Depth 40),$encoding)
 Stop-ScheduledTask -TaskName 'Race Operations Cloud Agent' -ErrorAction Stop
 Stop-ScheduledTask -TaskName 'Race Operations Backend' -ErrorAction Stop
 Start-Sleep -Seconds 2
 Start-ScheduledTask -TaskName 'Race Operations Backend' -ErrorAction Stop
 Start-ScheduledTask -TaskName 'Race Operations Cloud Agent' -ErrorAction Stop
 Write-Host "Configuration installed; original JSON saved in $backup"
 Write-Host 'DVR agent needs its separately reviewed updated Python file; then restart Race Operations DVR Agent on OBS PC.'
}catch{
 Copy-Item (Join-Path $backup 'server.json') -Destination $serverFile -Force
 Copy-Item (Join-Path $backup 'cloud-agent.json') -Destination $cloudFile -Force
 Start-ScheduledTask -TaskName 'Race Operations Backend' -ErrorAction SilentlyContinue
 Start-ScheduledTask -TaskName 'Race Operations Cloud Agent' -ErrorAction SilentlyContinue
 throw
}
