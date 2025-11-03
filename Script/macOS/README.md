# Pterodactyl Minecraft Server Backup Script - macOS

## Quick Start

### Interactive Mode (with menu)
Double-click `run-backup.command` or run:
```bash
cd "/Users/$(whoami)/Desktop/TinyFun Backups/Script/macOS"
./backup-servers.sh
```

### Automated Mode (backup all servers)
```bash
./backup-servers.sh auto
```

### Backup Specific Servers
```bash
# Backup servers by index (1=TinyHUB, 2=TinyPVP, 3=TinySMP, 4=TinyVLO)
./backup-servers.sh 1 3    # Backs up TinyHUB and TinySMP only
```

## Configuration

Edit the main configuration file in the root folder:
```bash
nano "../../backup-config.conf"
```

## Features

- ✅ Interactive menu for server selection
- ✅ Progress bar with percentage and speed
- ✅ Automatic size estimation based on previous backups
- ✅ Automatic backup rotation (keeps last 10 backups)
- ✅ Error logging
- ✅ Blue themed interface
- ✅ Works exactly the same as Linux and Windows versions

Check error log: `./backup-errors.log`
