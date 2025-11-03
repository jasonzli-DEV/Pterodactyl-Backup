#!/bin/bash

# Convenience wrapper script to run the backup
# This file can be double-clicked in Finder to run the backup

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Change to script directory
cd "$SCRIPT_DIR"

# Run the backup script
./backup-servers.sh

# Keep terminal open to see results
echo ""
echo "Press any key to close..."
read -n 1 -s
