#!/bin/bash
#
# install.sh - Installer for the Gemini System Modes framework
#

# --- Safety First ---
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root. Please use 'sudo ./install.sh'"
   exit 1
fi

echo "--- Gemini System Modes Installer ---"
echo

# --- Get Target User ---
# It's crucial to get the non-root user for sudoers and desktop files.
TARGET_USER=${SUDO_USER:-$(who -q | head -n1 | awk '{print $1}')}
read -p "Enter the username to configure for password-less sudo/GUI access [default: $TARGET_USER]: " -r
TARGET_USER="${REPLY:-$TARGET_USER}"

if ! id "$TARGET_USER" &>/dev/null; then
    echo "Error: User '$TARGET_USER' not found. Aborting."
    exit 1
fi

echo "Installing for user: $TARGET_USER"
TARGET_HOME=$(eval echo "~$TARGET_USER")

# --- Configuration ---
INSTALL_PATH=$(pwd)
BIN_PATH="$INSTALL_PATH/bin"
DESKTOP_PATH="$INSTALL_PATH/desktop"
DESKTOP_DEST_DIR="$TARGET_HOME/.local/share/applications"

# --- Step 1: Set Permissions ---
echo "1. Making scripts executable..."
chmod +x "$BIN_PATH"/*
echo "Done."
echo

# --- Step 2: Create Sudoers & Polkit Rules ---
echo "2. Configuring password-less execution..."
SUDOERS_FILE="/etc/sudoers.d/99-system-modes"
echo "Creating sudoers file: $SUDOERS_FILE"

# Create a rule that allows the target user to run the scripts without a password.
{
    echo "# Allows user $TARGET_USER to run system-modes scripts without a password."
    echo "$TARGET_USER ALL=(ALL) NOPASSWD: $BIN_PATH/full-power, $BIN_PATH/normal-mode, $BIN_PATH/power-save, $BIN_PATH/smart-auto, $BIN_PATH/kill-all, $BIN_PATH/hard-reset, $BIN_PATH/safe-shutdown"
} > "$SUDOERS_FILE"
chmod 0440 "$SUDOERS_FILE"
echo "Sudoers file created."

# Polkit rule for GUI applications
echo "Creating polkit rule..."
mkdir -p /etc/polkit-1/rules.d
POLKIT_FILE="/etc/polkit-1/rules.d/99-system-modes.rules"
{
    echo "// Allow user $TARGET_USER to run system-modes scripts without authentication"
    echo "polkit.addRule(function(action, subject) {"
    echo "    if (subject.user === \"$TARGET_USER\" &&"
    echo "        (action.id === \"org.freedesktop.policykit.exec.path\" &&"
    echo "         (action.lookup(\"program\") === \"$BIN_PATH/full-power\" ||"
    echo "          action.lookup(\"program\") === \"$BIN_PATH/normal-mode\" ||"
    echo "          action.lookup(\"program\") === \"$BIN_PATH/power-save\" ||"
    echo "          action.lookup(\"program\") === \"$BIN_PATH/smart-auto\"))) {"
    echo "        return polkit.Result.YES;"
    echo "    }"
    echo "});"
} > "$POLKIT_FILE"
echo "Polkit rule created."
echo "Done."
echo

# --- Step 3: Create CLI Symlinks ---
echo "3. Creating symbolic links in /usr/local/bin for CLI access..."
for script in "$BIN_PATH"/*; do
    script_name=$(basename "$script")
    # Don't create a symlink for the common script
    if [[ "$script_name" != "_common.sh" ]]; then
        ln -sf "$script" "/usr/local/bin/$script_name"
        echo "   -> Linked $script_name"
    fi
done
echo "Done."
echo

# --- Step 4: Install Desktop Files ---
echo "4. Installing .desktop files..."
mkdir -p "$DESKTOP_DEST_DIR"
for desktop_file in "$DESKTOP_PATH"/*.desktop; do
    # Replace the placeholder with the actual installation path
    sed "s|__INSTALL_PATH__|$INSTALL_PATH|g" "$desktop_file" > "$DESKTOP_DEST_DIR/$(basename "$desktop_file")"
    echo "   -> Installed $(basename "$desktop_file")"
done
# Change ownership of the desktop files to the target user
chown -R "$TARGET_USER:$TARGET_USER" "$DESKTOP_DEST_DIR"
# Update the desktop database for user $TARGET_USER...
sudo -u "$TARGET_USER" update-desktop-database "$DESKTOP_DEST_DIR"
echo "Done."
echo

# --- Final Message ---
echo "--- Installation Complete! ---"
echo
echo "To make the new commands available in your current terminal, run:"
echo "  source ~/.bashrc  (or ~/.zshrc)"
echo
echo "You can find the application launchers in your system's application menu."
echo "Enjoy your new powers!"
