#Requires -Version 5.1
# Audit startup and optionally enforce reboot startup for broadcast services.
# Does not change task actions, executable paths, passwords, or installed application files.
[CmdletBinding()]param(
 [Parameter(Mandatory=$true)][ValidateSet('Cloud','OBS')][string]$Role,
 [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if($Apply -and -not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
 throw 'Run elevated PowerShell to apply task settings.'
}
$names = if($Role -eq 'Cloud') {
 @('SponsorDeck Cloud','WEED Graphics Remote Cloud','Race Operations Backend','Race Operations Cloud Agent')
} else {
 @('SponsorDeck OBS Agent','WEED Graphics Remote OBS Agent','Race Operations DVR Agent')
}
$backupRoot=Join-Path $env:ProgramData ('BroadcastStartupAudit\'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
if($Apply){New-Item -ItemType Directory -Path $backupRoot -Force|Out-Null}
foreach($name in $names){
 $task=Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue
 if(-not $task){Write-Warning ('MISSING TASK: '+$name);continue}
 $boot=@($task.Triggers|Where-Object {$_.CimClass.CimClassName -eq 'MSFT_TaskBootTrigger'}).Count -gt 0
 $system=$task.Principal.UserId -in @('SYSTEM','S-1-5-18')
 $restart=$task.Settings.RestartCount
 Write-Host ('{0}: {1}; Boot={2}; SYSTEM={3}; RestartCount={4}; State={5}' -f $name,$task.TaskPath,$boot,$system,$restart,$task.State)
 if(-not $system){Write-Warning ('Task principal is not SYSTEM: '+$name+'; unattended boot may depend on stored credentials.')}
 if(-not $Apply){continue}
 $safeName=($name -replace '[^a-zA-Z0-9_-]','_')
 Export-ScheduledTask -TaskName $name -TaskPath $task.TaskPath | Set-Content -LiteralPath (Join-Path $backupRoot ($safeName+'.xml')) -Encoding UTF8
 $newTriggers=@($task.Triggers)
 if(-not $boot){$newTriggers+=New-ScheduledTaskTrigger -AtStartup}
 $settings=$task.Settings
 $settings.StartWhenAvailable=$true
 $settings.ExecutionTimeLimit=[timespan]::Zero
 $settings.RestartCount=3
 $settings.RestartInterval=New-TimeSpan -Minutes 1
 $params=@{TaskName=$name;TaskPath=$task.TaskPath;Settings=$settings}
 if(-not $boot){$params.Trigger=$newTriggers}
 Set-ScheduledTask @params | Out-Null
 Write-Host ('CONFIGURED: '+$name)
}
if($Apply){Write-Host ('Backup task definitions: '+$backupRoot)}
else{Write-Host 'Audit only. Use -Apply to enable boot triggers/recovery where tasks exist.'}
