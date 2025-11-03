# Minecraft Server Backup System - Setup Guide

## Quick Start

### 1. Configure Your Server Details

Edit `backup-servers.ps1` and update the configuration section at the top with your server details:

```powershell
$servers = @(
    @{
        Name = "TinyHUB"
        Host = "your.server.hostname.com"    # Your Pterodactyl server hostname
        Port = 2022                          # SFTP port (usually 2022 for Pterodactyl)
        Username = "username_here"           # SFTP username from Pterodactyl
        Password = "password_here"           # SFTP password from Pterodactyl
        RemotePath = "/home/container/"      # Remote directory to backup
        LocalFolder = "TinyHUB"              # Local folder name
    },
    # ... repeat for other servers
)
```

### 2. First-Time Setup

#### Install WinSCP PowerShell Module

The script will automatically install the WinSCP module on first run, but you can also install it manually:

1. Open PowerShell as Administrator
2. Run: `Install-Module -Name WinSCP -Force -Scope CurrentUser`

### 3. Run the Backup

#### Option A: Double-click `run-backup.bat`

This is the easiest way to run the backup script.

#### Option B: Run PowerShell script directly

```powershell
powershell.exe -ExecutionPolicy Bypass -File "backup-servers.ps1"
```

### 4. Schedule Automatic Backups (Every 2 Hours)

#### Using Task Scheduler:

1. Press `Win + R`, type `taskschd.msc`, and press Enter
2. Click "Create Task" (not "Create Basic Task")
3. **General Tab:**
   - Name: `Minecraft Server Backup`
   - Description: `Backs up Minecraft servers every 2 hours`
   - Select "Run whether user is logged on or not"
   - Check "Run with highest privileges"
   
4. **Triggers Tab:**
   - Click "New..."
   - Begin the task: "On a schedule"
   - Settings: "Daily"
   - Recur every: 1 days
   - Repeat task every: 2 hours
   - For a duration of: 1 day
   - Check "Enabled"
   - Click OK

5. **Actions Tab:**
   - Click "New..."
   - Action: "Start a program"
   - Program/script: `powershell.exe`
   - Add arguments: `-ExecutionPolicy Bypass -WindowStyle Hidden -File "c:\Users\jason\OneDrive\Desktop\TinyFun Backups\backup-servers.ps1"`
   - Start in: `c:\Users\jason\OneDrive\Desktop\TinyFun Backups`
   - Click OK

6. **Conditions Tab:**
   - Uncheck "Start the task only if the computer is on AC power" (if you want it to run on battery)

7. **Settings Tab:**
   - Check "Allow task to be run on demand"
   - Check "Run task as soon as possible after a scheduled start is missed"
   - If the running task does not end when requested: "Stop the existing instance"

8. Click OK and enter your Windows password if prompted

#### Using PowerShell (Alternative):

Run this command in PowerShell as Administrator:

```powershell
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-ExecutionPolicy Bypass -WindowStyle Hidden -File "c:\Users\jason\OneDrive\Desktop\TinyFun Backups\backup-servers.ps1"' -WorkingDirectory "c:\Users\jason\OneDrive\Desktop\TinyFun Backups"

$trigger = New-ScheduledTaskTrigger -Once -At "00:00" -RepetitionInterval (New-TimeSpan -Hours 2)

$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

Register-ScheduledTask -TaskName "Minecraft Server Backup" -Action $action -Trigger $trigger -Settings $settings -Description "Backs up Minecraft servers every 2 hours" -RunLevel Highest
```

## Features

✅ **Optimized Transfer**: Creates ZIP on the server first, then downloads (much faster than downloading individual files)
✅ **Real-time Progress**: Shows download progress with percentage and file size in MB
✅ **Automatic Cleanup**: Removes ZIP from server after download to save space
✅ **Compression**: Creates a local ZIP archive of each backup with date stamps
✅ **Date-stamped**: Each backup is named with the current date (MM-DD-YYYY.zip)
✅ **Automatic Rotation**: Keeps only the 10 most recent backups per server
✅ **Multi-Server**: Backs up all 4 servers in one run
✅ **Logging**: Console output shows progress and any errors

## How It Works (Optimized Process)

1. **Connect via SFTP**: Establishes secure connection to the Pterodactyl server
2. **Create ZIP on Server**: Runs zip command remotely to compress all server files
3. **Download ZIP with Progress**: Downloads the single ZIP file with real-time progress tracking
4. **Clean Remote ZIP**: Automatically deletes the ZIP from the server to save space
5. **Extract Locally**: Extracts the downloaded ZIP to a temporary folder
6. **Create Final Archive**: Creates a dated ZIP file in your backup folder
7. **Rotate Backups**: Removes old backups exceeding the maximum count (default: 10)
8. **Cleanup**: Removes all temporary files

This optimized approach is **much faster** than downloading thousands of individual files!

## Folder Structure

After running, your backup folder will look like this:

```
TinyFun Backups/
├── backup-servers.ps1
├── run-backup.bat
├── README.md
├── TinyHUB/
│   ├── 11-02-2025_140530.zip
│   ├── 11-02-2025_120530.zip
│   └── ... (up to 10 backups)
├── TinyPVP/
│   └── ...
├── TinySMP/
│   └── ...
└── TinyVLO/
    └── ...
```

## Getting Pterodactyl SFTP Details

1. Log in to your Pterodactyl panel
2. Go to your server
3. Click on "Settings" tab
4. Look for "SFTP Details" section
5. You'll find:
   - **Server Address**: Your host and port (e.g., `server.example.com:2022`)
   - **Username**: Usually starts with your server ID
   - **Password**: Your Pterodactyl account password

**Note**: The optimized script requires the `zip` command to be available on the server (standard on Linux systems). Most Pterodactyl servers have this by default.

## Troubleshooting

### "WinSCP module not found"
- Run PowerShell as Administrator
- Execute: `Install-Module -Name WinSCP -Force -Scope CurrentUser`

### "Cannot connect to server"
- Verify your SFTP credentials in the Pterodactyl panel
- Check that the server is online
- Ensure your firewall allows SFTP connections
- Verify the port number (usually 2022)

### "Execution Policy" error
- Right-click `run-backup.bat` and select "Run as Administrator"
- Or manually run: `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

### Script runs but no files are downloaded
- Check the `RemotePath` in the configuration
- Verify you have read permissions on the server
- Check the PowerShell window for error messages

## Manual Testing

Before scheduling, test the script manually:

1. Double-click `run-backup.bat`
2. Watch the console output for any errors
3. Check that ZIP files are created in each server folder
4. Verify the ZIP files contain your server files

## Configuration Options

### Change Backup Retention
Edit the `$maxBackups` variable in `backup-servers.ps1`:
```powershell
$maxBackups = 10  # Change to keep more or fewer backups
```

### Change Backup Location
Edit the `$backupRootPath` variable:
```powershell
$backupRootPath = "c:\Users\jason\OneDrive\Desktop\TinyFun Backups"
```

### Change Remote Path
If your server files are not in `/home/container/`, update the `RemotePath` for each server.

## Security Note

⚠️ **Important**: This script stores passwords in plain text. For better security:
- Ensure the script file has restricted permissions
- Don't share the script file
- Consider using SSH keys instead of passwords (requires WinSCP configuration)

## Support

If you encounter issues:
1. Check the PowerShell output for specific error messages
2. Verify your server credentials and connection
3. Ensure WinSCP module is installed
4. Check Windows Event Viewer for scheduled task errors
