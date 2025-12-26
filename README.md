# powershell-audiofix

This repo provides a small PowerShell script to set a specific Windows playback audio device after logon.

Files:
- `Set-DefaultAudioDevice.ps1` — main script. Call with `-DeviceName` (partial or full match). Optionally `-SetCommunications`.
- `Create-ScheduledTask-SetAudio.ps1` — helper to create a scheduled task that runs the script at user logon.

Quick start:

1. Open PowerShell (you can use non-elevated).
2. Run the script once to verify it works and to allow the module to be installed if needed:

```powershell
.
cd 'c:\scripts\powershell-audiofix'
.
.\Set-DefaultAudioDevice.ps1 -DeviceName "Your Device Name Here" -SetCommunications
```

3. If that succeeds, create a scheduled task to run at logon (replace device name):

```powershell
.
.
.
.
.
# from repo folder
.
.
.
.
# Example:
.
powershell -ExecutionPolicy Bypass -File .\Create-ScheduledTask-SetAudio.ps1 -DeviceName "Your Device Name Here"
```

Notes:
- The script attempts to install the `AudioDeviceCmdlets` module from PSGallery into the CurrentUser scope if missing.
- If the module install is blocked by policy, install it manually with: `Install-Module AudioDeviceCmdlets -Scope CurrentUser`.
- If you prefer a startup shortcut instead of a scheduled task, place a link to run the `Set-DefaultAudioDevice.ps1` script in the Windows Startup folder.

Thank you to frgnca for providing the used cmdlet https://github.com/frgnca/AudioDeviceCmdlets
