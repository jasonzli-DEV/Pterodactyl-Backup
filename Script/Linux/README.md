# Pterodactyl Minecraft Server Backup Script - Linux

## Quick Start

### Interactive Mode (with menu)
```bash
cd "/path/to/TinyFun Backups/Script/Linux"
./backup-servers.sh
```

### Automated Mode (backup all servers)
```bash
./backup-servers.sh auto
```

Or add to crontab for automated backups:
```bash
# Edit crontab
crontab -e

# Add this line to backup daily at 3 AM
0 3 * * * cd "/path/to/TinyFun Backups/Script/Linux" && ./backup-servers.sh auto
```

### Backup Specific Servers
```bash
# Backup servers by index (1=TinyHUB, 2=TinyPVP, 3=TinySMP, 4=TinyVLO)
./backup-servers.sh 1 3    # Backs up TinyHUB and TinySMP only
```

## Configuration

Edit the main configuration file:
```bash
nano "../backup-config.conf"
```

## Requirements

The script will automatically install:
- sshpass (for password authentication)
- sftp (usually pre-installed)
- zip/unzip (usually pre-installed)

Supported distributions:
- Ubuntu/Debian (apt)
- CentOS/RHEL (yum/dnf)
- Arch Linux (pacman)

## Features

- ✅ Interactive menu for server selection
- ✅ Progress bar with percentage and speed
- ✅ Automatic size estimation based on previous backups
- ✅ Automatic backup rotation (keeps last 10 backups)
- ✅ Error logging
- ✅ Blue themed interface
- ✅ Works exactly the same as macOS and Windows versions

## File Structure

```
TinyFun Backups/
├── backup-config.conf          # Main configuration file
├── Script/
│   ├── backup-servers.sh       # Main unified script
│   ├── Linux/
│   │   └── backup-servers.sh   # Linux launcher
│   └── macOS/
│       └── backup-servers.sh   # macOS launcher
├── TinyHUB/                    # Backup folder for TinyHUB
├── TinyPVP/                    # Backup folder for TinyPVP
├── TinySMP/                    # Backup folder for TinySMP
└── TinyVLO/                    # Backup folder for TinyVLO
```

## Troubleshooting

Check the error log:
```bash
cat "../Script/backup-errors.log"
```

## License

Free to use and modify.
