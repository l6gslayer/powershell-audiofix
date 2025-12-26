<#
Creates a scheduled task that runs the Set-DefaultAudioDevice script at user logon.
Usage: Run this from an elevated or regular prompt depending on task settings.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$DeviceName,

    [string]$TaskName = "SetDefaultAudioDevice",
    [string]$ScriptPath = "$PSScriptRoot\Set-DefaultAudioDevice.ps1"
)

if (-not (Test-Path $ScriptPath)) {
    Write-Error "Script not found at $ScriptPath"
    exit 1
}

$action = New-ScheduledTaskAction -Execute 'PowerShell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ScriptPath`" -DeviceName `"$DeviceName`""
$trigger = New-ScheduledTaskTrigger -AtLogOn
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -RunLevel Limited -User $env:USERNAME -Force

Write-Host "Scheduled task '$TaskName' registered to run at logon for user $env:USERNAME." -ForegroundColor Green
