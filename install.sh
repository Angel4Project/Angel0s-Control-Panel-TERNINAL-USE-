#!/bin/bash
# Angel0s Control Panel - Universal Installer
# This script installs the control panel for the current user.

set -e # Exit immediately if a command exits with a non-zero status.

# --- Configuration ---
INSTALL_DIR="$HOME/.angelos-control"
SOURCE_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

echo "🚀 Starting Angel0s Control Panel Installation..."

# --- Step 1: Copy Project Files ---
echo "→ Copying project files to $INSTALL_DIR..."
mkdir -p "$HOME/.angelos-control" # Ensure base directory exists
# Use rsync for efficient copy, excluding .git and other dev files
rsync -av --progress "$SOURCE_DIR/" "$INSTALL_DIR/" --exclude ".git" --exclude "*.md" --exclude "install.sh"
echo "✔ Project files copied."

# --- Step 2: Install Dependencies ---
echo "→ Installing required dependencies (sudo required)..."
if command -v apt-get &> /dev/null; then
    sudo apt-get update && sudo apt-get install -y \
        jq curl lm-sensors htop sysstat smartmontools python3-pip figlet toilet btop
elif command -v dnf &> /dev/null; then
    sudo dnf install -y jq curl lm_sensors htop sysstat smartmontools python3-pip figlet toilet btop
elif command -v pacman &> /dev/null; then
    sudo pacman -Syu --noconfirm jq curl lm-sensors htop sysstat smartmontools python-pip figlet toilet btop
else
    echo "⚠️ Could not determine package manager. Please install dependencies manually:"
    echo "   jq, curl, lm-sensors, htop, sysstat, smartmontools, python3-pip, figlet, toilet, btop"
fi
echo "✔ Dependencies installed."

# --- Step 3: Set Permissions ---
echo "→ Setting permissions for executable scripts..."
chmod +x "$INSTALL_DIR/bin/"*.sh
chmod +x "$INSTALL_DIR/ai-modules/"*.sh
echo "✔ Permissions set."

# --- Step 4: Create Global Commands ---
echo "→ Creating global commands (sudo required)..."
sudo ln -sf "$INSTALL_DIR/bin/menu.sh" "/usr/local/bin/angelos"
sudo ln -sf "$INSTALL_DIR/bin/menu.sh" "/usr/local/bin/acp"
sudo ln -sf "$INSTALL_DIR/bin/menu.sh" "/usr/local/bin/menu"
echo "✔ Global commands created."

# --- Step 5: Setup User Alias ---
BASHRC_FILE="$HOME/.bashrc"
ZSHRC_FILE="$HOME/.zshrc"
ALIAS_CMD="alias b='sudo $INSTALL_DIR/bin/menu.sh'"
ALIAS_COMMENT="# Angel0s Control Panel Quick-Launch"

add_alias() {
    local rc_file=$1
    if [ -f "$rc_file" ]; then
        if ! grep -q "$ALIAS_CMD" "$rc_file"; then
            echo "→ Adding 'b' alias to $rc_file..."
            echo "" >> "$rc_file"
            echo "$ALIAS_COMMENT" >> "$rc_file"
            echo "$ALIAS_CMD" >> "$rc_file"
            echo "✔ Alias added. Please run 'source $rc_file' or open a new terminal."
        else
            echo "→ 'b' alias already exists in $rc_file. Skipping."
        fi
    fi
}

add_alias "$BASHRC_FILE"
add_alias "$ZSHRC_FILE"

# --- Finalization ---
echo -e "\n🎉 \033[1;32mInstallation Complete!\033[0m"
echo "To get started, open a new terminal and type:"
echo -e "  \033[1;36mb\033[0m"
echo "Enjoy your new professional control panel!"
