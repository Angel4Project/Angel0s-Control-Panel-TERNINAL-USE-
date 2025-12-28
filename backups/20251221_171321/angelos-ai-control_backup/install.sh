#!/bin/bash
#
# angelos-ai-control/install.sh
#
# Comprehensive installer for the Angelos AI Control framework.
# This script handles dependency installation, environment detection,
# machine-specific configuration generation, sudoers/polkit setup,
# symlinking, and desktop integration.
#

# --- Safety First ---
if [[ $EUID -ne 0 ]]; then
   echo "ERROR: This script must be run as root. Please use 'sudo ./install.sh'"
   exit 1
fi

# Determine PROJECT_ROOT relative to the installer script
SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Source utility library (assuming it's already there from Phase 1)
# This uses its own PROJECT_ROOT detection, but we ensure it's loaded.
# shellcheck source=../lib/load_lib.sh
source "$PROJECT_ROOT/lib/load_lib.sh"

log "--- Angelos AI Control Installer ---"
warn "Starting installation process. This may take some time."

# --- Get Target User ---
TARGET_USER=${SUDO_USER:-$(who -q | head -n1 | awk '{print $1}')}
if [ -z "$TARGET_USER" ]; then
    error "Cannot determine the target user. Please specify it manually."
fi
read -p "Enter the username to configure for system access [default: $TARGET_USER]: " -r
TARGET_USER="${REPLY:-$TARGET_USER}"

if ! id "$TARGET_USER" &>/dev/null; then
    error "User '$TARGET_USER' not found. Aborting."
fi

TARGET_HOME=$(eval echo "~$TARGET_USER")
log "Installing for user: $TARGET_USER (Home: $TARGET_HOME)"

# --- 1. Detect OS and Package Manager ---
log "Detecting operating system and package manager..."
PACKAGE_MANAGER=""
if is_command_available "apt"; then
    PACKAGE_MANAGER="apt"
    OS_TYPE="debian"
    log "Detected Debian/Ubuntu/Pop!_OS based system. Using 'apt'."
elif is_command_available "pacman"; then
    PACKAGE_MANAGER="pacman"
    OS_TYPE="arch"
    log "Detected Arch-based system. Using 'pacman'."
else
    error "No supported package manager (apt/pacman) found. Aborting."
fi

# --- 2. Install System Dependencies ---
log "Installing system dependencies..."
DEPENDENCIES_FILE="$PROJECT_ROOT/install/dependencies.txt"
if [ ! -f "$DEPENDENCIES_FILE" ]; then
    error "Dependency file '$DEPENDENCIES_FILE' not found. Aborting."
fi

APT_PACKAGES=$(grep "^apt:" "$DEPENDENCIES_FILE" | cut -d: -f2 | tr -d '\n' | xargs)
PACMAN_PACKAGES=$(grep "^pacman:" "$DEPENDENCIES_FILE" | cut -d: -f2 | tr -d '\n' | xargs)
PIP_PACKAGES=$(grep "^pip:" "$DEPENDENCIES_FILE" | cut -d: -f2 | tr -d '\n' | xargs)

if [ "$PACKAGE_MANAGER" = "apt" ]; then
    log "Updating apt repositories..."
    apt update || warn "Failed to update apt repositories."
    log "Installing apt packages: $APT_PACKAGES"
    apt install -y $APT_PACKAGES || error "Failed to install required apt packages. Aborting."
elif [ "$PACKAGE_MANAGER" = "pacman" ]; then
    log "Updating pacman repositories..."
    pacman -Sy --noconfirm || warn "Failed to update pacman repositories."
    log "Installing pacman packages: $PACMAN_PACKAGES"
    pacman -S --noconfirm $PACMAN_PACKAGES || error "Failed to install required pacman packages. Aborting."
fi
success "System dependencies installed."

# --- 3. Install Python Dependencies ---
log "Installing Python dependencies via pip..."
assert_command "python3" "Python 3 is required."
assert_command "pip" "pip is required for Python packages. Ensure python3-pip is installed."

# Ensure pip is up-to-date
python3 -m pip install --upgrade pip > /dev/null 2>&1 || warn "Failed to upgrade pip."

log "Installing pip packages: $PIP_PACKAGES"
sudo -u "$TARGET_USER" python3 -m pip install $PIP_PACKAGES || error "Failed to install required Python packages. Aborting."
success "Python dependencies installed."

# --- 4. Generate Machine-Specific Configuration ---
log "Running environment detection and config generation..."
assert_command "$PROJECT_ROOT/install/detect_env.sh" "detect_env.sh script not found or not executable."
assert_command "$PROJECT_ROOT/install/generate_config.sh" "generate_config.sh script not found or not executable."

# Pass PROJECT_ROOT to generate_config.sh
PROJECT_ROOT="$PROJECT_ROOT" "$PROJECT_ROOT/install/generate_config.sh" || error "Failed to generate machine configuration. Aborting."
success "Machine-specific configuration generated."

# --- 5. Setup Binary Scripts ---
log "Setting up binary scripts..."
BIN_DIR="$PROJECT_ROOT/bin"
DESKTOP_DEST_DIR="$TARGET_HOME/.local/share/applications"

# Make all bin scripts executable
chmod +x "$BIN_DIR"/* || error "Failed to make bin scripts executable."

# Create symlinks in /usr/local/bin
log "Creating symlinks in /usr/local/bin..."
for script in "$BIN_DIR"/*; do
    script_name=$(basename "$script")
    # Only symlink actual user-callable scripts, not internal ones or the menu script
    # The menu script needs a symlink for the alias to work smoothly
    if [[ "$script_name" != "ai.py" && "$script_name" != "load_lib.sh" && "$script_name" != "utils.sh" ]]; then
        ln -sf "$script" "/usr/local/bin/$script_name"
        log "   -> Linked $script_name"
    fi
done
success "Binary scripts set up."

# --- 6. Configure Sudoers for Password-less Execution ---
log "Configuring sudoers for password-less execution..."
SUDOERS_FILE="/etc/sudoers.d/99-angelos-ai-control"
echo "# Allows user $TARGET_USER to run angelos-ai-control scripts without a password." > "$SUDOERS_FILE"
# List all scripts in bin that should run with sudo
# This includes all mode scripts, the menu, and the ai-assist entry point
for script in "$BIN_DIR"/*; do
    script_name=$(basename "$script")
    if [[ "$script_name" != "ai.py" && "$script_name" != "load_lib.sh" && "$script_name" != "utils.sh" ]]; then
        echo "$TARGET_USER ALL=(ALL) NOPASSWD: $script" >> "$SUDOERS_FILE"
    fi
done
chmod 0440 "$SUDOERS_FILE" || error "Failed to set permissions for sudoers file."
success "Sudoers configured."

# --- 7. Configure Polkit for GUI Execution ---
log "Configuring Polkit for GUI execution..."
POLKIT_DIR="/etc/polkit-1/rules.d"
mkdir -p "$POLKIT_DIR" || error "Failed to create Polkit directory."
POLKIT_FILE="$POLKIT_DIR/99-angelos-ai-control.rules"

echo "// Allow user $TARGET_USER to run angelos-ai-control scripts without authentication" > "$POLKIT_FILE"
echo "polkit.addRule(function(action, subject) {" >> "$POLKIT_FILE"
echo "    if (subject.user === \"$TARGET_USER\" &&" >> "$POLKIT_FILE"
echo "        (action.id === \"org.freedesktop.policykit.exec.path\")) {" >> "$POLKIT_FILE"
echo "        var scripts = [" >> "$POLKIT_FILE"
# Add all bin scripts to the polkit rule
for script in "$BIN_DIR"/*; do
    script_name=$(basename "$script")
    if [[ "$script_name" != "ai.py" && "$script_name" != "load_lib.sh" && "$script_name" != "utils.sh" ]]; then
        echo "            \"$script\"," >> "$POLKIT_FILE"
    fi
done
# Remove trailing comma from the last entry (simple but effective for this loop)
sed -i '$ s/,$//' "$POLKIT_FILE"
echo "        ];" >> "$POLKIT_FILE"
echo "        for (var i = 0; i < scripts.length; i++) {" >> "$POLKIT_FILE"
echo "            if (action.lookup(\"program\") === scripts[i]) {" >> "$POLKIT_FILE"
echo "                return polkit.Result.YES;" >> "$POLKIT_FILE"
echo "            }" >> "$POLKIT_FILE"
echo "        }" >> "$POLKIT_FILE"
echo "    }" >> "$POLKIT_FILE"
echo "});" >> "$POLKIT_FILE"
success "Polkit rule created."

# --- 8. Setup Bash Alias ---
log "Setting up bash alias 'b' for the control panel menu..."
BASHRC_ALIAS="alias b='sudo $PROJECT_ROOT/bin/menu'"
if ! grep -q "$BASHRC_ALIAS" "$TARGET_HOME/.bashrc"; then
    echo "" | sudo -u "$TARGET_USER" tee -a "$TARGET_HOME/.bashrc" > /dev/null
    echo "# Alias for Angelos AI Control Panel Menu" | sudo -u "$TARGET_USER" tee -a "$TARGET_HOME/.bashrc" > /dev/null
    echo "$BASHRC_ALIAS" | sudo -u "$TARGET_USER" tee -a "$TARGET_HOME/.bashrc" > /dev/null
    success "Alias 'b' added to $TARGET_HOME/.bashrc."
else
    warn "Alias 'b' already exists in $TARGET_HOME/.bashrc. Skipping."
fi

# --- 9. Create Desktop Launcher for Control Panel Menu ---
log "Creating desktop launcher for the Control Panel Menu..."
MENU_DESKTOP_FILE="$PROJECT_ROOT/desktop/angelos-control-panel.desktop"
cat << EOF > "$MENU_DESKTOP_FILE"
[Desktop Entry]
Version=1.0
Name=Angelos Control Panel
Comment=Central menu for Angelos AI System Control
Exec=gnome-terminal -- /bin/bash -c "sudo $PROJECT_ROOT/bin/menu; echo; read -p 'Press Enter to close this window.'"
Icon=applications-utilities
Terminal=false
Type=Application
Categories=System;
Name[he_IL]=לוח בקרה לאנג'לוס
EOF

# Copy to user's applications directory
mkdir -p "$DESKTOP_DEST_DIR" || error "Failed to create desktop destination directory."
cp "$MENU_DESKTOP_FILE" "$DESKTOP_DEST_DIR/" || error "Failed to copy desktop file."
chown "$TARGET_USER:$TARGET_USER" "$DESKTOP_DEST_DIR/$(basename "$MENU_DESKTOP_FILE")" || warn "Failed to change ownership of desktop file."

# Update desktop database
log "Updating desktop database for user $TARGET_USER..."
sudo -u "$TARGET_USER" update-desktop-database "$DESKTOP_DEST_DIR" || warn "Failed to update desktop database."

success "Desktop launcher created and installed."

log "--- Installation Complete! ---"
warn "IMPORTANT: To use the 'b' alias, please open a NEW terminal session or run 'source ~/.bashrc'."
success "Angelos AI Control system is now installed."
