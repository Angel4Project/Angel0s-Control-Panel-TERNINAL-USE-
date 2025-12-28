#!/bin/bash
#
# angelos-ai-control/uninstall.sh
#
# Uninstaller for the Angelos AI Control framework.
# This script reverts all changes made by install.sh.
#

# --- Safety First ---
if [[ $EUID -ne 0 ]]; then
   echo "ERROR: This script must be run as root. Please use 'sudo ./uninstall.sh'" 
   exit 1
fi

# Determine PROJECT_ROOT relative to the installer script
SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Source utility library (assuming it's still there)
# shellcheck source=../lib/load_lib.sh
source "$PROJECT_ROOT/lib/load_lib.sh"

log "--- Angelos AI Control Uninstaller ---"
warn "Starting uninstallation process. This will remove system-wide configurations."

# --- Get Target User ---
TARGET_USER=${SUDO_USER:-$(who -q | head -n1 | awk '{print $1}')}
if [ -z "$TARGET_USER" ]; then
    error "Cannot determine the target user. Please specify it manually." 1
fi
read -p "Enter the username for which the framework was installed [default: $TARGET_USER]: " -r
TARGET_USER="${REPLY:-$TARGET_USER}"

if ! id "$TARGET_USER" &>/dev/null; then
    error "User '$TARGET_USER' not found. Aborting." 1
fi

TARGET_HOME=$(eval echo "~$TARGET_USER")
log "Uninstalling for user: $TARGET_USER (Home: $TARGET_HOME)"


# --- 1. Remove Symlinks from /usr/local/bin ---
log "Removing symlinks from /usr/local/bin..."
BIN_DIR="$PROJECT_ROOT/bin"
for script in "$BIN_DIR"/*; do
    script_name=$(basename "$script")
    if [[ "$script_name" != "ai.py" && "$script_name" != "load_lib.sh" && "$script_name" != "utils.sh" ]]; then
        if [ -L "/usr/local/bin/$script_name" ] && [ "$(readlink "/usr/local/bin/$script_name")" = "$script" ]; then
            rm -f "/usr/local/bin/$script_name"
            log "   -> Removed /usr/local/bin/$script_name"
        fi
    fi
done
success "Symlinks removed."

# --- 2. Remove Sudoers File ---
log "Removing sudoers file..."
SUDOERS_FILE="/etc/sudoers.d/99-angelos-ai-control"
if [ -f "$SUDOERS_FILE" ]; then
    rm -f "$SUDOERS_FILE"
    success "Removed $SUDOERS_FILE."
else
    warn "Sudoers file '$SUDOERS_FILE' not found. Skipping."
fi

# --- 3. Remove Polkit Rule ---
log "Removing Polkit rule..."
POLKIT_FILE="/etc/polkit-1/rules.d/99-angelos-ai-control.rules"
if [ -f "$POLKIT_FILE" ]; then
    rm -f "$POLKIT_FILE"
    success "Removed $POLKIT_FILE."
else
    warn "Polkit rule '$POLKIT_FILE' not found. Skipping."
fi

# --- 4. Remove Bash Alias ---
log "Removing bash alias 'b' from $TARGET_HOME/.bashrc..."
BASHRC_ALIAS="alias b='sudo $PROJECT_ROOT/bin/menu'"
if grep -q "$BASHRC_ALIAS" "$TARGET_HOME/.bashrc"; then
    sudo -u "$TARGET_USER" sed -i "\%^# Alias for Angelos AI Control Panel Menu$%d" "$TARGET_HOME/.bashrc"
    sudo -u "$TARGET_USER" sed -i "\%^$BASHRC_ALIAS$%d" "$TARGET_HOME/.bashrc"
    success "Alias 'b' removed from $TARGET_HOME/.bashrc."
else
    warn "Alias 'b' not found in $TARGET_HOME/.bashrc. Skipping."
fi

# --- 5. Remove Desktop Launcher ---
log "Removing desktop launcher for the Control Panel Menu..."
DESKTOP_DEST_DIR="$TARGET_HOME/.local/share/applications"
MENU_DESKTOP_FILENAME="angelos-control-panel.desktop"
if [ -f "$DESKTOP_DEST_DIR/$MENU_DESKTOP_FILENAME" ]; then
    rm -f "$DESKTOP_DEST_DIR/$MENU_DESKTOP_FILENAME"
    success "Removed $DESKTOP_DEST_DIR/$MENU_DESKTOP_FILENAME."
    
    # Update desktop database
    log "Updating desktop database for user $TARGET_USER..."
    sudo -u "$TARGET_USER" update-desktop-database "$DESKTOP_DEST_DIR" || warn "Failed to update desktop database."
else
    warn "Desktop launcher '$DESKTOP_DEST_DIR/$MENU_DESKTOP_FILENAME' not found. Skipping."
fi

# --- 6. Clean Up Generated Configuration Files ---
log "Cleaning up generated configuration files..."
GENERATED_CONFIG_FILES=(
    "$CONFIG_DIR/machine.json"
)
for conf_file in "${GENERATED_CONFIG_FILES[@]}"; do
    if [ -f "$conf_file" ]; then
        rm -f "$conf_file"
        log "   -> Removed $conf_file"
    fi
done
success "Generated configuration files removed."

# --- 7. Remove Python Packages (Optional/Warning) ---
warn "WARNING: Python packages (e.g., google-generativeai) are typically managed by the user's pip."
warn "They will NOT be uninstalled automatically to avoid breaking other user applications."
warn "If you wish to uninstall them, please do so manually using 'pip uninstall google-generativeai'."

# --- Final Prompt for Project Directory Removal ---
log "--- Uninstallation Complete! ---"
read -p "Do you want to remove the project directory '$PROJECT_ROOT' itself? (y/N): " -r
if [[ "$REPLY" =~ ^[yY]$ ]]; then
    log "Removing project directory: $PROJECT_ROOT"
    rm -rf "$PROJECT_ROOT"
    success "Project directory removed."
else
    warn "Project directory '$PROJECT_ROOT' not removed. You can remove it manually."
fi

success "Angelos AI Control system has been uninstalled."
