<#
.SYNOPSIS
  Sets the default Windows playback audio device by name using the AudioDeviceCmdlets module.

.DESCRIPTION
  Installs `AudioDeviceCmdlets` from PSGallery for the current user if missing, then finds a
  playback device whose name contains the provided `-DeviceName` string and sets it as the
  default (multimedia) device. Optionally also sets the communications role.

.PARAMETER DeviceName
  Partial or full device name to match.

.PARAMETER SetCommunications
  If present, set the device as the default Communications device as well.

.EXAMPLE
  .\Set-DefaultAudioDevice.ps1 -DeviceName "USB Audio Device" -SetCommunications
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$DeviceName,

    [switch]$SetCommunications
)

function Ensure-AudioModule {
    if (-not (Get-Module -ListAvailable -Name AudioDeviceCmdlets)) {
        Write-Verbose "AudioDeviceCmdlets not found. Installing to CurrentUser scope..."
        try {
            Install-Module -Name AudioDeviceCmdlets -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
        } catch {
            Write-Error "Failed to install AudioDeviceCmdlets: $_"
            return $false
        }
    }
    try {
        Import-Module AudioDeviceCmdlets -ErrorAction Stop
        return $true
    } catch {
        Write-Error "Failed to import AudioDeviceCmdlets: $_"
        return $false
    }
}

if (-not (Ensure-AudioModule)) {
    Write-Error "AudioDeviceCmdlets module is required. Please install it manually from PSGallery and re-run."
    exit 1
}

# Find matching playback devices (case-insensitive contains match)
try {
    $all = Get-AudioDevice -List
} catch {
    Write-Error "Failed to enumerate audio devices: $_"
    exit 1
}

$candidates = $all | Where-Object { $_.Name -like "*$DeviceName*" -and ($_.Type -eq 'Playback' -or $_.Type -eq 'Render' -or $_.Role -eq $null) }

if (-not $candidates -or $candidates.Count -eq 0) {
    Write-Error "No matching playback device found for name: $DeviceName"
    Write-Host "Available playback devices:" -ForegroundColor Yellow
    $all | Where-Object { $_.Type -eq 'Playback' -or $_.Type -eq 'Render' } | Select-Object Name, Id
    exit 2
}

# Prefer exact name match, otherwise first candidate
$device = $candidates | Where-Object { $_.Name -eq $DeviceName } | Select-Object -First 1
if (-not $device) { $device = $candidates | Select-Object -First 1 }

Write-Host "Setting default audio device to:`n  $($device.Name)" -ForegroundColor Green

if (Get-Command Set-AudioDevice -ErrorAction SilentlyContinue) {
    try {
        if ($SetCommunications) {
            # Setting by ID sets both the default and communication device
            Set-AudioDevice -ID $device.Id -ErrorAction Stop
        } else {
            # Set as default device only (do not change communication device)
            Set-AudioDevice -ID $device.Id -DefaultOnly -ErrorAction Stop
        }
        Write-Host "Default device set successfully." -ForegroundColor Green
    } catch {
        Write-Error "Failed to set default device via AudioDeviceCmdlets: $_"
        exit 3
    }
} else {
    Write-Error "Expected cmdlet Set-AudioDevice not found in module. Please ensure AudioDeviceCmdlets is installed correctly."
    exit 4
}