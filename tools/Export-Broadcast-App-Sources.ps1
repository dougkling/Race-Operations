#Requires -Version 5.1
# Export a sanitized SOURCE-ONLY snapshot of the installed broadcast applications.
# Does NOT include credentials, runtime state, assets, virtualenvs, or recordings.
[CmdletBinding()]param(
 [ValidateSet('Both','SponsorDeck','WEEDGraphicsRemote')][string]$App='Both',
 [string]$Destination=(Join-Path $env:USERPROFILE 'Desktop\Broadcast-Git-Source')
)
$ErrorActionPreference='Stop'
$set=if($App -eq 'Both'){@('SponsorDeck','WEEDGraphicsRemote')}else{@($App)}
$time=Get-Date -Format 'yyyyMMdd-HHmmss'
foreach($name in $set){
 $src=if($name -eq 'SponsorDeck'){'C:\SponsorDeck'}else{'C:\WEEDGraphicsRemote'}
 if(-not(Test-Path -LiteralPath $src)){Write-Warning "$src not found on this PC";continue}
 $dest=Join-Path $Destination "$name-$time"
 New-Item -ItemType Directory -Path $dest -Force|Out-Null
 $copied=@()
 # Explicit source allowlist. Never collect unknown config files or hidden state.
 $allow=if($name -eq 'SponsorDeck'){
  @('agent\agent.py','agent\overlay.html','cloud\server.py','cloud\controller.html','cloud\login.html','cloud\requirements.txt','requirements.txt')
 }else{
  @('agent\agent.py','agent\inventory.py','cloud\server.py','web\controller.html','web\login.html','requirements.txt','README.md')
 }
 foreach($rel in $allow){
  $file=Join-Path $src $rel
  if(-not(Test-Path -LiteralPath $file -PathType Leaf)){continue}
  $target=Join-Path $dest $rel
  New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force|Out-Null
  Copy-Item -LiteralPath $file -Destination $target
  $copied+= [pscustomobject]@{path=($rel -replace '\\','/');sha256=(Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash}
 }
 foreach($folder in @('scripts','tests')){
  $dir=Join-Path $src $folder
  if(-not(Test-Path -LiteralPath $dir)){continue}
  Get-ChildItem -LiteralPath $dir -Recurse -File | Where-Object {
   $_.Extension -in @('.ps1','.py','.js','.html','.css','.md') -and $_.FullName -notmatch '[\\/](?:config|secrets|keys|backup|\.venv|__pycache__)[\\/]'
  } | ForEach-Object {
   $rel=$_.FullName.Substring($src.Length).TrimStart('\')
   $target=Join-Path $dest $rel
   New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force|Out-Null
   Copy-Item -LiteralPath $_.FullName -Destination $target
   $copied+= [pscustomobject]@{path=($rel -replace '\\','/');sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
  }
 }
 $manifest=[pscustomobject]@{application=$name;capturedUTC=(Get-Date).ToUniversalTime().ToString('o');sourceRoot=$src;sourceOnly=$true;files=$copied}
 $manifest|ConvertTo-Json -Depth 8|Set-Content (Join-Path $dest 'SOURCE-MANIFEST.json') -Encoding UTF8
 $gitignore=@'
.venv/
venv/
__pycache__/
*.pyc
config*.ps1
*secret*
*token*
*.key
*.pem
*.sqlite*
*.db
logs/
backups/
recordings/
'@
 Set-Content (Join-Path $dest '.gitignore') -Value $gitignore -Encoding UTF8
 Write-Host "SOURCE-ONLY SNAPSHOT: $dest ($($copied.Count) files)"
 Write-Warning 'Review all source code for embedded secrets before pushing. This is not a complete deployable release; media/config omitted intentionally.'
}
