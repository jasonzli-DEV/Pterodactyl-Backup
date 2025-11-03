# ============================================================================
# Pterodactyl Minecraft Server Backup Script - Windows Version
# ============================================================================
# This script automatically backs up your Minecraft servers from Pterodactyl
# Compatible with: Windows 10, Windows 11, Windows Server 2016+
# ============================================================================

# Determine paths
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$PARENT_DIR = Split-Path -Parent $SCRIPT_DIR
$BACKUP_ROOT_PATH = Split-Path -Parent $PARENT_DIR
$CONFIG_FILE = Join-Path $PARENT_DIR "backup-config.conf"

# Log files
$ERROR_LOG_FILE = Join-Path $SCRIPT_DIR "backup-errors.log"
$SIZE_CACHE_FILE = Join-Path $SCRIPT_DIR ".backup-sizes.cache"

# Load configuration
if (-not (Test-Path $CONFIG_FILE)) {
    Write-Host "Error: Configuration file not found at $CONFIG_FILE" -ForegroundColor Red
    Write-Host "Please make sure backup-config.conf exists in the Script folder." -ForegroundColor Red
    exit 1
}

# Parse INI-style configuration
$SERVERS = @()
$MAX_BACKUPS = 10
$currentServer = $null
$serverData = @{}

Get-Content $CONFIG_FILE | ForEach-Object {
    $line = $_.Trim()
    
    # Skip comments and empty lines
    if ($line -match '^#' -or $line -eq '') {
        return
    }
    
    # Check for server section
    if ($line -match '^\[SERVER_\d+\]') {
        # Save previous server if exists
        if ($currentServer -and $serverData.Count -gt 0) {
            $serverString = "$($serverData.Name)|$($serverData.Host)|$($serverData.Port)|$($serverData.Username)|$($serverData.Password)|$($serverData.Remote_Path)|$($serverData.Local_Folder)"
            $SERVERS += $serverString
            $serverData = @{}
        }
        $currentServer = $line
        return
    }
    
    # Parse key-value pairs
    if ($line -match '^([^:]+):\s*(.*)$') {
        $key = $Matches[1].Trim().Replace(' ', '_')
        $value = $Matches[2].Trim()
        
        if ($key -eq 'MAX_BACKUPS') {
            $MAX_BACKUPS = [int]$value
        }
        elseif ($currentServer) {
            $serverData[$key] = $value
        }
    }
}

# Save last server
if ($currentServer -and $serverData.Count -gt 0) {
    $serverString = "$($serverData.Name)|$($serverData.Host)|$($serverData.Port)|$($serverData.Username)|$($serverData.Password)|$($serverData.Remote_Path)|$($serverData.Local_Folder)"
    $SERVERS += $serverString
}

# ============================================================================
# FUNCTIONS
# ============================================================================


function Log-Error {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $ERROR_LOG_FILE -Value "[$timestamp] ERROR: $Message"
}

function Log-Info {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $ERROR_LOG_FILE -Value "[$timestamp] INFO: $Message"
}

function Show-Banner {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "      Pterodactyl Minecraft Server Backup - Windows" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
}

function Show-Menu {
    param([array]$SelectedServers)
    
    Clear-Host
    Show-Banner
    Write-Host "Please select servers to backup:" -ForegroundColor Blue
    Write-Host ""
    
    $i = 1
    foreach ($serverConfig in $SERVERS) {
        $parts = $serverConfig -split '\|'
        $name = $parts[0]
        $host = $parts[1]
        
        if ($SelectedServers -contains $i) {
            Write-Host "  " -NoNewline
            Write-Host "[✓]" -ForegroundColor Green -NoNewline
            Write-Host " $i. " -NoNewline
            Write-Host "$name" -ForegroundColor White -NoNewline
            Write-Host " ($host)"
        }
        else {
            Write-Host "  [ ] $i. $name ($host)" -ForegroundColor Gray
        }
        $i++
    }
    
    Write-Host ""
    Write-Host "  [A] Select All" -ForegroundColor Cyan
    Write-Host "  [N] Select None" -ForegroundColor Cyan
    Write-Host "  [S] Start Backup" -ForegroundColor Green
    Write-Host "  [Q] Quit" -ForegroundColor Red
    Write-Host ""
    Write-Host "Enter your choice: " -ForegroundColor Blue -NoNewline
}

function Check-Requirements {
    Write-Host "Checking requirements..." -ForegroundColor Blue
    Log-Info "Starting requirement check"
    
    $allGood = $true
    
    # Check for Posh-SSH module
    if (-not (Get-Module -ListAvailable -Name Posh-SSH)) {
        Write-Host "Installing Posh-SSH module..." -ForegroundColor Yellow
        try {
            Install-Module -Name Posh-SSH -Force -Scope CurrentUser -ErrorAction Stop
            Write-Host "✓ Posh-SSH installed successfully." -ForegroundColor Green
            Log-Info "Posh-SSH installed successfully"
        }
        catch {
            Write-Host "✗ Failed to install Posh-SSH module." -ForegroundColor Red
            Write-Host "  Please run PowerShell as Administrator and try again." -ForegroundColor Yellow
            Log-Error "Failed to install Posh-SSH: $_"
            $allGood = $false
        }
    }
    
    if ($allGood) {
        Write-Host "✓ All requirements met." -ForegroundColor Green
        Log-Info "All requirements met"
        return $true
    }
    else {
        Write-Host "✗ Some requirements could not be satisfied." -ForegroundColor Red
        Log-Error "Requirements check failed"
        return $false
    }
}

function Download-ViaSFTP {
    param(
        [string]$Hostname,
        [int]$Port,
        [string]$Username,
        [string]$Password,
        [string]$RemotePath,
        [string]$LocalPath,
        [string]$ServerName
    )
    
    Write-Host "  Using SFTP download method" -ForegroundColor Blue
    Log-Info "Using SFTP method for $ServerName"
    
    Write-Host "  Starting download..." -ForegroundColor Blue
    
    # Read estimated size from cache
    $estimatedSizeMB = 0
    if (Test-Path $SIZE_CACHE_FILE) {
        $cacheContent = Get-Content $SIZE_CACHE_FILE | Where-Object { $_ -match "^${ServerName}=" }
        if ($cacheContent) {
            $estimatedSizeMB = [double]($cacheContent -split '=')[1]
        }
    }
    
    try {
        # Import Posh-SSH module
        Import-Module Posh-SSH -ErrorAction Stop
        
        # Create secure password
        $securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
        $credential = New-Object System.Management.Automation.PSCredential($Username, $securePassword)
        
        # Create SFTP session
        $session = New-SFTPSession -ComputerName $Hostname -Port $Port -Credential $credential -AcceptKey -ErrorAction Stop
        
        if ($estimatedSizeMB -gt 0) {
            Write-Host "  Downloading from $Hostname (estimated: $estimatedSizeMB MB)..." -ForegroundColor Blue
        }
        else {
            Write-Host "  Downloading from $Hostname..." -ForegroundColor Blue
        }
        
        $startTime = Get-Date
        
        # Start background download job
        $downloadJob = Start-Job -ScriptBlock {
            param($SessionId, $RemotePath, $LocalPath)
            Import-Module Posh-SSH
            $session = Get-SFTPSession -SessionId $SessionId
            Get-SFTPChildItem -SessionId $SessionId -Path $RemotePath -Recursive | ForEach-Object {
                $item = $_
                if (-not $item.IsDirectory) {
                    $relativePath = $item.FullName.Substring($RemotePath.Length).TrimStart('/')
                    $localFile = Join-Path $LocalPath $relativePath
                    $localDir = Split-Path $localFile -Parent
                    if (-not (Test-Path $localDir)) {
                        New-Item -ItemType Directory -Path $localDir -Force | Out-Null
                    }
                    Get-SFTPFile -SessionId $SessionId -RemoteFile $item.FullName -LocalPath $localFile -Overwrite
                }
            }
        } -ArgumentList $session.SessionId, $RemotePath, $LocalPath
        
        # Monitor progress
        while ($downloadJob.State -eq 'Running') {
            if (Test-Path $LocalPath) {
                $currentCount = (Get-ChildItem -Path $LocalPath -Recurse -File -ErrorAction SilentlyContinue).Count
                $currentSizeKB = (Get-ChildItem -Path $LocalPath -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1KB
                $currentSizeMB = [math]::Round($currentSizeKB / 1024, 2)
                
                $elapsed = ((Get-Date) - $startTime).TotalSeconds
                if ($elapsed -gt 0 -and $currentSizeMB -gt 0) {
                    $speed = [math]::Round($currentSizeMB / $elapsed, 2)
                    
                    $barWidth = 30
                    $percent = 0
                    
                    if ($estimatedSizeMB -gt 0) {
                        $percent = [math]::Min(100, [math]::Round(($currentSizeMB * 100) / $estimatedSizeMB))
                        $filled = [math]::Round(($barWidth * $percent) / 100)
                        
                        $bar = "█" * $filled + "░" * ($barWidth - $filled)
                        Write-Host "`r  [$bar] $percent% | Files: $currentCount | Downloaded: $currentSizeMB/$estimatedSizeMB MB | Speed: $speed MB/s   " -NoNewline -ForegroundColor Cyan
                    }
                    else {
                        $filled = [int]($elapsed % ($barWidth + 1))
                        $bar = "█" * $filled + "░" * ($barWidth - $filled)
                        Write-Host "`r  [$bar] Files: $currentCount | Downloaded: $currentSizeMB MB | Speed: $speed MB/s   " -NoNewline -ForegroundColor Cyan
                    }
                }
                else {
                    Write-Host "`r  Connecting and downloading...   " -NoNewline -ForegroundColor Blue
                }
            }
            Start-Sleep -Milliseconds 500
        }
        
        # Wait for job to complete
        $downloadJob | Wait-Job | Out-Null
        $jobError = $downloadJob | Receive-Job 2>&1
        Remove-Job $downloadJob
        
        # Remove SFTP session
        Remove-SFTPSession -SessionId $session.SessionId | Out-Null
        
        Write-Host ""
        
        # Get final stats
        $fileCount = (Get-ChildItem -Path $LocalPath -Recurse -File -ErrorAction SilentlyContinue).Count
        $finalSizeKB = (Get-ChildItem -Path $LocalPath -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1KB
        $finalSizeMB = [math]::Round($finalSizeKB / 1024, 2)
        
        if ($fileCount -gt 0) {
            Write-Host "  ✓ Download completed! $fileCount files ($finalSizeMB MB)" -ForegroundColor Green
            Log-Info "Download successful for $ServerName ($fileCount files, $finalSizeMB MB)"
            
            # Save size to cache
            $cacheEntry = "${ServerName}=${finalSizeMB}"
            if (Test-Path $SIZE_CACHE_FILE) {
                $cacheLines = Get-Content $SIZE_CACHE_FILE | Where-Object { $_ -notmatch "^${ServerName}=" }
                $cacheLines += $cacheEntry
                $cacheLines | Set-Content $SIZE_CACHE_FILE
            }
            else {
                $cacheEntry | Set-Content $SIZE_CACHE_FILE
            }
            
            return $true
        }
        else {
            Write-Host "  ✗ Download failed - no files downloaded" -ForegroundColor Red
            Log-Error "Download failed for $ServerName"
            return $false
        }
    }
    catch {
        Write-Host ""
        Write-Host "  ✗ SFTP error: $_" -ForegroundColor Red
        Log-Error "SFTP failed for ${ServerName}: $_"
        return $false
    }
}

function Create-ZipArchive {
    param(
        [string]$SourcePath,
        [string]$DestinationPath
    )
    
    Write-Host "  Creating zip archive..." -ForegroundColor Blue
    
    if (Test-Path $DestinationPath) {
        Remove-Item $DestinationPath -Force
    }
    
    try {
        Compress-Archive -Path "$SourcePath\*" -DestinationPath $DestinationPath -CompressionLevel Optimal -ErrorAction Stop
        Write-Host "  ✓ Archive created: $(Split-Path $DestinationPath -Leaf)" -ForegroundColor Green
        Log-Info "Archive created: $DestinationPath"
        return $true
    }
    catch {
        Write-Host "  ✗ Error creating archive: $_" -ForegroundColor Red
        Log-Error "Failed to create archive: $DestinationPath - $_"
        return $false
    }
}

function Rotate-Backups {
    param(
        [string]$BackupFolder,
        [int]$MaxBackups
    )
    
    $backups = Get-ChildItem -Path $BackupFolder -Filter "*.zip" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
    $backupCount = $backups.Count
    
    if ($backupCount -gt $MaxBackups) {
        Write-Host "  Found $backupCount backups. Removing oldest $($backupCount - $MaxBackups)..." -ForegroundColor Blue
        Log-Info "Rotating backups in $BackupFolder"
        
        $backups | Select-Object -Skip $MaxBackups | ForEach-Object {
            Remove-Item $_.FullName -Force
            Write-Host "  Deleted: $($_.Name)" -ForegroundColor Gray
            Log-Info "Deleted old backup: $($_.Name)"
        }
    }
    else {
        Write-Host "  ✓ Backup count ($backupCount) is within limit ($MaxBackups)" -ForegroundColor Green
    }
}

function Start-BackupProcess {
    param([array]$SelectedIndices)
    
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "           Starting Backup Process" -ForegroundColor Cyan
    Write-Host "           Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    Log-Info "========== Backup session started =========="
    
    if (-not (Check-Requirements)) {
        Write-Host "Failed to meet requirements. Exiting." -ForegroundColor Red
        Log-Error "Failed to meet requirements. Backup aborted."
        exit 1
    }
    
    if ($SelectedIndices.Count -eq 0) {
        $SelectedIndices = 1..$SERVERS.Count
    }
    
    foreach ($index in $SelectedIndices) {
        $arrayIndex = $index - 1
        
        if ($arrayIndex -lt 0 -or $arrayIndex -ge $SERVERS.Count) {
            continue
        }
        
        $serverConfig = $SERVERS[$arrayIndex]
        $parts = $serverConfig -split '\|'
        $serverName = $parts[0]
        $serverHost = $parts[1]
        $serverPort = [int]$parts[2]
        $serverUsername = $parts[3]
        $serverPassword = $parts[4]
        $serverRemotePath = $parts[5]
        $serverLocalFolder = $parts[6]
        
        Write-Host ""
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
        Write-Host "Processing: $serverName" -ForegroundColor Cyan
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
        Write-Host ""
        Log-Info "Processing server: $serverName"
        
        $serverFolder = Join-Path $BACKUP_ROOT_PATH $serverLocalFolder
        $tempRoot = Join-Path $BACKUP_ROOT_PATH ".temp"
        $tempDownloadPath = Join-Path $tempRoot $serverLocalFolder
        
        New-Item -ItemType Directory -Path $serverFolder -Force | Out-Null
        New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
        
        if (Test-Path $tempDownloadPath) {
            Remove-Item $tempDownloadPath -Recurse -Force
        }
        New-Item -ItemType Directory -Path $tempDownloadPath -Force | Out-Null
        
        if (Download-ViaSFTP -Hostname $serverHost -Port $serverPort -Username $serverUsername -Password $serverPassword -RemotePath $serverRemotePath -LocalPath $tempDownloadPath -ServerName $serverName) {
            $dateString = Get-Date -Format "MM-dd-yyyy"
            $zipNumber = 1
            $zipFilename = "$dateString.zip"
            $zipPath = Join-Path $serverFolder $zipFilename
            
            while (Test-Path $zipPath) {
                $zipNumber++
                $zipFilename = "${dateString}_${zipNumber}.zip"
                $zipPath = Join-Path $serverFolder $zipFilename
            }
            
            if (Create-ZipArchive -SourcePath $tempDownloadPath -DestinationPath $zipPath) {
                Rotate-Backups -BackupFolder $serverFolder -MaxBackups $MAX_BACKUPS
            }
        }
        else {
            Write-Host "  ✗ Failed to backup $serverName" -ForegroundColor Red
            Log-Error "Failed to backup $serverName"
        }
        
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
        Write-Host "Completed: $serverName" -ForegroundColor Cyan
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
        Write-Host ""
    }
    
    $tempRoot = Join-Path $BACKUP_ROOT_PATH ".temp"
    if (Test-Path $tempRoot) {
        Write-Host "Cleaning up temporary files..." -ForegroundColor Blue
        Remove-Item $tempRoot -Recurse -Force
        Write-Host "✓ Temporary files cleaned up" -ForegroundColor Green
        Log-Info "Temporary folder cleaned up"
    }
    
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "           Backup Process Completed!" -ForegroundColor Green
    Write-Host "           Finished: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    Log-Info "========== Backup session completed =========="
}

# ============================================================================
# MAIN
# ============================================================================

# Check if running interactively
$isInteractive = $args.Count -eq 0 -and [Environment]::UserInteractive -and -not [Console]::IsInputRedirected

if ($isInteractive) {
    # Interactive mode
    $selectedServers = @()
    
    while ($true) {
        Show-Menu -SelectedServers $selectedServers
        $choice = Read-Host
        
        switch -Regex ($choice) {
            '^[1-9][0-9]*$' {
                $num = [int]$choice
                if ($num -le $SERVERS.Count) {
                    if ($selectedServers -contains $num) {
                        $selectedServers = $selectedServers | Where-Object { $_ -ne $num }
                    }
                    else {
                        $selectedServers += $num
                    }
                }
            }
            '^[Aa]$' {
                $selectedServers = 1..$SERVERS.Count
            }
            '^[Nn]$' {
                $selectedServers = @()
            }
            '^[Ss]$' {
                if ($selectedServers.Count -eq 0) {
                    Clear-Host
                    Show-Banner
                    Write-Host "No servers selected. Please select at least one server." -ForegroundColor Yellow
                    Write-Host ""
                    Write-Host "Press Enter to continue..." -NoNewline
                    Read-Host
                }
                else {
                    Clear-Host
                    Start-BackupProcess -SelectedIndices $selectedServers
                    Write-Host ""
                    Write-Host "Press Enter to return to menu or Ctrl+C to exit..." -ForegroundColor Blue -NoNewline
                    Read-Host
                }
            }
            '^[Qq]$' {
                Clear-Host
                Write-Host "Goodbye!" -ForegroundColor Cyan
                Write-Host ""
                exit 0
            }
        }
    }
}
else {
    # Automated mode
    if ($args.Count -gt 0) {
        Start-BackupProcess -SelectedIndices $args
    }
    else {
        Start-BackupProcess -SelectedIndices @()
    }
}
