# Pterodactyl Minecraft Server Backup System# Pterodactyl Minecraft Server Backup System



![License](https://img.shields.io/badge/license-MIT-blue.svg)This automated backup solution downloads files from your Pterodactyl Minecraft servers via SFTP, creates dated zip archives, and manages backup rotation.

![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-lightgrey)

## ✨ Features

Automated backup solution for Pterodactyl Minecraft servers. Downloads files via SFTP, creates dated zip archives, and manages backup rotation with a beautiful blue-themed interface.

- **Multi-Server Support**: Backup multiple servers in one run

## ✨ Features- **Interactive Menu**: Select which servers to backup with a user-friendly interface

- **Automated Mode**: Run unattended for scheduled backups

- 🎮 **Multi-Server Support** - Backup unlimited servers in one run- **Progress Tracking**: Real-time download progress with speed and file count

- 🖱️ **Interactive Menu** - User-friendly Pterodactyl-style selection interface- **Smart Estimation**: Uses previous backup sizes to estimate progress

- ⚡ **Automated Mode** - Perfect for cron jobs and scheduled tasks- **Automatic Rotation**: Keeps only the newest backups (configurable)

- 📊 **Real-Time Progress** - Live progress bars with speed and file count- **Blue Theme**: Clean, professional terminal output

- 🧠 **Smart Estimation** - Uses previous backup sizes for accurate progress- **Cross-Platform**: Works on macOS, Linux, and Windows

- 🔄 **Automatic Rotation** - Keeps only newest backups (configurable)

- 🎨 **Blue Theme** - Clean, professional terminal output## 📁 Project Structure

- 🌐 **Cross-Platform** - Works seamlessly on macOS, Linux, and Windows

```

## 📸 ScreenshotsTinyFun Backups/

├── Script/

```│   ├── backup-config.conf      # Main configuration file

═══════════════════════════════════════════════════════════│   ├── macOS/

      Pterodactyl Minecraft Server Backup - macOS│   │   ├── backup-servers.sh   # macOS backup script

═══════════════════════════════════════════════════════════│   │   ├── run-backup.command  # Double-click launcher

│   │   └── README.md

Please select servers to backup:│   ├── Linux/

│   │   ├── backup-servers.sh   # Linux backup script

  [✓] 1. TinyHUB (virginia.enderbit.com)│   │   └── README.md

  [✓] 2. TinyPVP (virginia.enderbit.com)│   └── Windows/

  [ ] 3. TinySMP (virginia.enderbit.com)│       ├── backup-servers.ps1  # Windows backup script

  [ ] 4. TinyVLO (virginia.enderbit.com)│       ├── run-backup.bat      # Double-click launcher

│       └── README.md

  [A] Select All├── TinyHUB/                    # Server backup folders

  [N] Select None├── TinyPVP/

  [S] Start Backup├── TinySMP/

  [Q] Quit├── TinyVLO/

└── README.md                   # This file

Enter your choice:```

```

## ⚙️ Configuration

```

[████████████████████░░░░░░░░░░] 65% | Files: 523 | Downloaded: 285.12/441.91 MB | Speed: 12.35 MB/sEdit `Script/backup-config.conf` to configure your servers:

```

```bash

## 🚀 Quick StartSERVERS=(

    "ServerName|Host|Port|Username|Password|RemotePath|LocalFolder"

### 1. Configuration)



1. **Copy the example config:**MAX_BACKUPS=10

   ```bash```

   cp Script/backup-config.conf.example Script/backup-config.conf

   ```See the config file for detailed instructions and examples.



2. **Fill in your server details** in `Script/backup-config.conf`:## 🚀 Quick Start

   ```ini

   [SERVER_1]### macOS

   Name: MyMinecraftServer```bash

   Host: panel.example.comcd "Script/macOS"

   Port: 2022chmod +x backup-servers.sh

   Username: myuser.abc12345./backup-servers.sh

   Password: MySecurePassword123```

   Remote_Path: /home/container/

   Local_Folder: MyMinecraftServerOr double-click `run-backup.command`

   ```

### Linux

3. **Find your SFTP details** in Pterodactyl:```bash

   - Log into your Pterodactyl panelcd Script/Linux

   - Go to your server → Settings tabchmod +x backup-servers.sh

   - Look for "SFTP Details" section./backup-servers.sh

```

### 2. Run the Script

### Windows

#### macOSRight-click `Script/Windows/backup-servers.ps1` and select "Run with PowerShell"

```bash

cd "Script/macOS"Or double-click `run-backup.bat`

chmod +x backup-servers.sh

./backup-servers.sh## 📋 Usage

```

Or double-click `run-backup.command`### Interactive Mode

Simply run the script without arguments to see the menu:

#### Linux- Select individual servers by number

```bash- Press `A` to select all

cd Script/Linux- Press `N` to deselect all

chmod +x backup-servers.sh- Press `S` to start backup

./backup-servers.sh- Press `Q` to quit

```

### Automated Mode

#### WindowsRun all servers:

Right-click `Script/Windows/backup-servers.ps1` → "Run with PowerShell"```bash

./backup-servers.sh

Or double-click `run-backup.bat````



## 📋 Usage ModesRun specific servers by index:

```bash

### Interactive Mode./backup-servers.sh 1 3 4

Run without arguments for the interactive menu:```

```bash

./backup-servers.shPerfect for cron jobs or scheduled tasks!

```

- Select servers by number (1, 2, 3...)## 📦 Backup Format

- Press `A` to select all

- Press `N` to deselect allBackups are saved as: `MM-DD-YYYY.zip` (or `MM-DD-YYYY_2.zip` if multiple backups on same day)

- Press `S` to start backup

- Press `Q` to quitLocation: `{BackupRoot}/{ServerName}/MM-DD-YYYY.zip`



### Automated Mode## 🔄 Automatic Cleanup

Run all servers automatically (perfect for cron jobs):

```bash- Temporary download files are stored in `.temp/` during backup

./backup-servers.sh- All temp files are automatically deleted after completion

```- Old backups are rotated based on `MAX_BACKUPS` setting



Run specific servers by index:## 🛠️ Requirements

```bash

./backup-servers.sh 1 3 4### macOS

```- Homebrew (auto-installed if needed)

- sshpass (auto-installed via Homebrew)

### Schedule Automatic Backups- zip/unzip (pre-installed)

- sftp (pre-installed)

#### macOS/Linux (cron)

```bash### Linux

# Edit crontab- sshpass (auto-installed)

crontab -e- zip/unzip (auto-installed if needed)

- bc (auto-installed if needed)

# Add this line to backup daily at 3 AM- sftp (usually pre-installed)

0 3 * * * cd "/path/to/TinyFun Backups/Script/macOS" && ./backup-servers.sh > /dev/null 2>&1

```### Windows

- PowerShell 5.1 or later

#### Windows (Task Scheduler)- Posh-SSH module (auto-installed)

1. Open Task Scheduler

2. Create Basic Task## 📊 Progress Display

3. Set trigger (e.g., Daily at 3:00 AM)

4. Action: Start a program```

5. Program: `powershell.exe`[████████████████░░░░░░░░░░] 65% | Files: 523 | Downloaded: 285.12/441.91 MB | Speed: 12.35 MB/s

6. Arguments: `-File "C:\path\to\Script\Windows\backup-servers.ps1"````



## 📦 Backup Format## 📝 Logs



- **Filename:** `MM-DD-YYYY.zip` (or `MM-DD-YYYY_2.zip` for multiple backups same day)Logs are stored in the platform-specific Script folder:

- **Location:** `[Desktop]/TinyFun Backups/[ServerName]/`- `backup-errors.log` - Detailed error and info logging

- **Temp files:** Downloaded to `.temp/` during backup (auto-cleaned)- `.backup-sizes.cache` - Previous download sizes for estimation



## 🛠️ Requirements## 🔐 Security



### macOS- Config file contains sensitive credentials - keep it secure!

- Homebrew (auto-installed if needed)- Consider using file permissions: `chmod 600 backup-config.conf`

- sshpass (auto-installed via Homebrew)- Never commit the config file to public repositories

- Built-in: zip, unzip, sftp

## 🤝 Support

### Linux

- sshpass (auto-installed)For issues or questions, check the platform-specific README files in each Script subfolder.

- zip, unzip (auto-installed if needed)

- bc calculator (auto-installed if needed)## 📄 License

- Built-in: sftp

This project is provided as-is for personal use.

### Windows
- PowerShell 5.1 or later
- Posh-SSH module (auto-installed)

*All dependencies are automatically installed when you first run the script!*

## 🔧 Configuration Options

### MAX_BACKUPS
```ini
MAX_BACKUPS: 10
```
Number of backups to keep per server. Older backups are automatically deleted.

### Server Fields
- **Name:** Friendly display name (e.g., "MyServer", "Survival")
- **Host:** SFTP hostname from Pterodactyl (e.g., "panel.example.com")
- **Port:** SFTP port, usually `2022`
- **Username:** SFTP username from Pterodactyl (format: `username.serverid`)
- **Password:** Your server password
- **Remote_Path:** Server file path, usually `/home/container/`
- **Local_Folder:** Local folder name for backups

## 📁 Project Structure

```
TinyFun Backups/
├── Script/
│   ├── backup-config.conf.example  # Example configuration
│   ├── backup-config.conf          # Your configuration (gitignored)
│   ├── macOS/
│   │   ├── backup-servers.sh       # macOS script
│   │   └── run-backup.command      # Double-click launcher
│   ├── Linux/
│   │   └── backup-servers.sh       # Linux script
│   └── Windows/
│       ├── backup-servers.ps1      # Windows script
│       └── run-backup.bat          # Double-click launcher
├── [ServerName]/                   # Backup folders (gitignored)
├── .gitignore
└── README.md
```

## 🔐 Security

⚠️ **Important:** Your `backup-config.conf` contains passwords in plain text!

- ✅ The config file is automatically excluded from git (`.gitignore`)
- ✅ Set file permissions: `chmod 600 Script/backup-config.conf`
- ✅ Never share your config file
- ✅ Never commit config to public repositories

## 📊 Logs

Logs are stored in each platform's Script folder:
- `backup-errors.log` - Detailed logging
- `.backup-sizes.cache` - Previous backup sizes for progress estimation

## ❓ Troubleshooting

### "Permission denied" error
```bash
chmod +x backup-servers.sh
```

### "Configuration file not found"
Make sure `backup-config.conf` exists in the `Script/` folder

### "Connection failed"
- Verify SFTP details in Pterodactyl panel
- Test connection with FileZilla or another SFTP client
- Check if server is online

### Progress shows > 100%
This means the download is larger than the cached estimate. Not a problem!

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - feel free to use it for personal or commercial projects.

## 🙏 Acknowledgments

- Built for Pterodactyl Panel users
- Inspired by the Pterodactyl installer script interface
- Community-driven development

---

**Made with ❤️ for the Minecraft server community**

🐛 Found a bug? [Open an issue](https://github.com/yourusername/pterodactyl-backup/issues)
⭐ Like this project? Give it a star!
