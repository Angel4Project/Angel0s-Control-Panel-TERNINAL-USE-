#!/bin/bash
#
# _common.sh - Shared functions and variables for system-modes
# This is not an executable script. It is meant to be sourced by other scripts.
#

# --- Configuration ---
# Absolute path to the project root
# This is determined by resolving the symlink to the script's real location
SCRIPT_DIR=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
PROJECT_ROOT=$(dirname "$SCRIPT_DIR")

# Config files
PROFILES_CONF="$PROJECT_ROOT/config/power_profiles.json"
APPS_CONF="$PROJECT_ROOT/config/apps.conf"
SERVICES_CONF="$PROJECT_ROOT/config/services.conf"
AUTO_MODE_CONF="$PROJECT_ROOT/config/auto_mode.conf"

# Log file
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/system-modes.log"

# --- Colors for output ---
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[0;33m'
COLOR_RED='\033[0;31m'
COLOR_NC='\033[0m' # No Color

# --- Logging ---
# Usage: log "Your message here"
log() {
    local timestamp
    timestamp=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] $1" | tee -a "$LOG_FILE"
}

# --- System & Safety Checks ---
# Check if running as root
assert_root() {
    if [[ $EUID -ne 0 ]]; then
        log "${COLOR_RED}Error: This script must be run as root.${COLOR_NC}"
        exit 1
    fi
}

# Check for required commands
assert_command() {
    if ! command -v "$1" &> /dev/null; then
        log "${COLOR_RED}Error: Required command '$1' not found. Please install it.${COLOR_NC}"
        exit 1
    fi
}

# --- Core Functions ---

# Set System76 Power Profile
# Usage: set_s76_profile "performance"
set_s76_profile() {
    local profile=$1
    log "Setting System76 power profile to '$profile'..."
    if ! system76-power profile "$profile"; then
        log "${COLOR_RED}Error: Failed to set System76 power profile.${COLOR_NC}"
        return 1
    fi
    log "${COLOR_GREEN}System76 power profile is now '$profile'.${COLOR_NC}"
}

# Set CPU governor for all cores
# Usage: set_cpu_governor "performance"
set_cpu_governor() {
    local governor=$1
    log "Setting CPU governor to '$governor'..."
    if ! cpupower frequency-set -g "$governor"; then
        log "${COLOR_RED}Error: Failed to set CPU governor. Is 'cpupower' installed?${COLOR_NC}"
        return 1
    fi
    log "${COLOR_GREEN}CPU governor is now '$governor'.${COLOR_NC}"
}

# Set kernel VM swappiness
# Usage: set_vm_swappiness 10
set_vm_swappiness() {
    local swappiness=$1
    log "Setting vm.swappiness to '$swappiness'..."
    if ! sysctl vm.swappiness="$swappiness"; then
        log "${COLOR_RED}Error: Failed to set vm.swappiness.${COLOR_NC}"
        return 1
    fi
    log "${COLOR_GREEN}vm.swappiness is now '$swappiness'.${COLOR_NC}"
}

# Set kernel VFS cache pressure
# Usage: set_vfs_cache_pressure 50
set_vfs_cache_pressure() {
    local pressure=$1
    log "Setting vm.vfs_cache_pressure to '$pressure'..."
    if ! sysctl vm.vfs_cache_pressure="$pressure"; then
        log "${COLOR_RED}Error: Failed to set vm.vfs_cache_pressure.${COLOR_NC}"
        return 1
    fi
    log "${COLOR_GREEN}vm.vfs_cache_pressure is now '$pressure'.${COLOR_NC}"
}

# Get CPU Temperature
# Usage: get_cpu_temp
get_cpu_temp() {
    # This path is based on the hardware survey
    local temp_path="/sys/class/thermal/thermal_zone2/temp"
    if [ -f "$temp_path" ]; then
        echo "$(( $(cat "$temp_path") / 1000 ))"
    else
        echo "0" # Return 0 if sensor is not found
    fi
}

# Pause configured applications
pause_configured_apps() {
    local conf_file="$PROJECT_ROOT/config/apps_to_pause.conf"
    if [ ! -f "$conf_file" ]; then return; fi

    log "Pausing configured applications..."
    while IFS= read -r app; do
        if [[ -n "$app" && ! "$app" =~ ^\s*# ]]; then
            log "Pausing processes matching '$app' for user '$SUDO_USER'..."
            if sudo -u "$SUDO_USER" pkill -f -STOP "$app"; then
                log "${COLOR_GREEN}Paused processes matching '$app'.${COLOR_NC}"
            fi
        fi
    done < "$conf_file"
}

# Resume configured applications
resume_configured_apps() {
    local conf_file="$PROJECT_ROOT/config/apps_to_pause.conf"
    if [ ! -f "$conf_file" ]; then return; fi
    
    log "Resuming any paused applications..."
    while IFS= read -r app; do
        if [[ -n "$app" && ! "$app" =~ ^\s*# ]]; then
            # We don't need to log every single resume, just do it.
            sudo -u "$SUDO_USER" pkill -f -CONT "$app" &> /dev/null
        fi
    done < "$conf_file"
    log "${COLOR_GREEN}Resume signal sent to all previously paused application types.${COLOR_NC}"
}

# Clear system caches
# See https://www.tecmint.com/clear-ram-memory-cache-buffer-and-swap-space-on-linux/
clear_system_caches() {
    log "Clearing system page cache, dentries, and inodes..."
    sync
    if ! echo 3 > /proc/sys/vm/drop_caches; then
        log "${COLOR_RED}Error: Failed to clear system caches.${COLOR_NC}"
        return 1
    fi
    log "${COLOR_GREEN}System caches cleared.${COLOR_NC}"
}

# Manage systemd services
# Usage: manage_service "stop" "docker.service"
manage_service() {
    local action=$1
    local service=$2
    log "Attempting to '$action' service: $service"
    if systemctl is-active --quiet "$service"; then
        if ! systemctl "$action" "$service"; then
            log "${COLOR_RED}Error: Failed to '$action' service '$service'.${COLOR_NC}"
            return 1
        fi
        log "${COLOR_GREEN}Service '$service' has been ${action}ed.${COLOR_NC}"
    else
        log "${COLOR_YELLOW}Service '$service' was not running.${COLOR_NC}"
    fi
}

# Function to be called on exit to restore default cursor
cleanup() {
    tput cnorm # Restore cursor
}
trap cleanup EXIT

# Initial setup
mkdir -p "$LOG_DIR"
touch "$LOG_FILE"
