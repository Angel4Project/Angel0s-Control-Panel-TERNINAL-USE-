#!/bin/bash
#
# uninstall.sh - Uninstaller for the Gemini System Modes framework
#

# --- Safety First ---
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root. Please use 'sudo ./uninstall.sh'" 
   exit 1
fi

echo "--- Gemini System Modes Uninstaller ---"
echo

# --- Get Target User ---
TARGET_USER=${SUDO_USER:-$(who -q | head -n1 | awk '{print $1}')}
read -p "Enter the username for which the framework was installed [default: $TARGET_USER]: " -r
TARGET_USER="${REPLY:-$TARGET_USER}"

if ! id "$TARGET_USER" &>/dev/null; then
    echo "Error: User '$TARGET_USER' not found. Aborting."
    exit 1
fi

echo "Uninstalling for user: $TARGET_USER"
TARGET_HOME=$(eval echo "~$TARGET_USER")

# --- Configuration ---
BIN_PATH="$(pwd)/bin"
DESKTOP_DEST_DIR="$TARGET_HOME/.local/share/applications"

# --- Step 1: Remove Sudoers & Polkit ---
echo "1. Removing sudoers and polkit rules..."
SUDOERS_FILE="/etc/sudoers.d/99-system-modes"
if [ -f "$SUDOERS_FILE" ]; then
    rm -f "$SUDOERS_FILE"
    echo "Removed $SUDOERS_FILE"
fi

POLKIT_FILE="/etc/polkit-1/rules.d/99-system-modes.rules"
if [ -f "$POLKIT_FILE" ]; then
    rm -f "$POLKIT_FILE"
    echo "Removed $POLKIT_FILE"
fi
echo "Done."
echo

# --- Step 2: Remove CLI Symlinks ---
echo "2. Removing symbolic links from /usr/local/bin..."
for script in "$BIN_PATH"/*; do
    script_name=$(basename "$script")
    if [[ "$script_name" != "_common.sh" ]]; then
        rm -f "/usr/local/bin/$script_name"
        echo "   -> Removed $script_name"
    fi
done
echo "Done."
echo

# --- Step 3: Remove Desktop Files ---
echo "3. Removing .desktop files..."
DESKTOP_FILES=(
    "full-power.desktop"
    "normal-mode.desktop"
    "power-save.desktop"
    "smart-auto.desktop"
    "kill-all.desktop"
    "hard-reset.desktop"
    "safe-shutdown.desktop"
)
for desktop_file in "${DESKTOP_FILES[@]}"; do
    rm -f "$DESKTOP_DEST_DIR/$desktop_file"
    echo "   -> Removed $desktop_file"
done
# Update the desktop database
echo "Updating desktop database for user $TARGET_USER..."
sudo -u "$TARGET_USER" update-desktop-database "$DESKTOP_DEST_DIR"
echo "Done."
echo

# --- Final Message ---
echo "--- Uninstallation Complete! ---"
echo
echo "The project directory '$(pwd)' has not been deleted."
echo "You can now safely remove it if you wish."
