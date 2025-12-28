#!/bin/bash
# Auto-recovery script for Angel0s Control Panel

echo "🔧 Angel0s System Recovery Tool"
echo "================================"

# Check what's broken
if [[ ! -d "/home/angel0s/.angelos-control" ]]; then
    echo "❌ Control directory missing. Restoring from backup..."
    # Look for latest backup
    latest_backup=$(find /home/angel0s/ -name "angelos-backup-*.tar.gz" -type f | sort -r | head -1)
    if [[ -n "$latest_backup" ]]; then
        tar -xzf "$latest_backup" -C /home/angel0s/
        echo "✅ Restored from: $latest_backup"
    else
        echo "⚠️  No backup found. Cannot automatically restore. Please reinstall from the source directory."
    fi
fi

# Recreate symlinks
echo "🔗 Recreating system links..."
sudo ln -sf /home/angel0s/.angelos-control/bin/menu.sh /usr/local/bin/angelos
sudo ln -sf /home/angel0s/.angelos-control/bin/menu.sh /usr/local/bin/acp

# Fix permissions
echo "🔐 Fixing permissions..."
chown -R angel0s:angel0s /home/angel0s/.angelos-control
chmod -R 755 /home/angel0s/.angelos-control/bin/
chmod 644 /home/angel0s/.angelos-control/lib/core.sh

echo "✅ Recovery complete! Run 'b' in a new terminal to test."
