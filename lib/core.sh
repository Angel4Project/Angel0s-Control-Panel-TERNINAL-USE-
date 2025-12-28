#!/bin/bash
# Angel0s Control Panel - Core Functions Library
# Military-Grade System Control Framework
# Version: 3.0.0
# Created: $(date)

# === GLOBAL CONFIGURATION (PORTABLE) ===
# The ANGELOS_HOME variable is now determined dynamically based on the script's location.
# This allows the project to be installed anywhere on the system.
export ANGELOS_HOME
ANGELOS_HOME="$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")"

export ANGELOS_BIN="$ANGELOS_HOME/bin"
export ANGELOS_LIB="$ANGELOS_HOME/lib"
export ANGELOS_CONFIG="$ANGELOS_HOME/config"
export ANGELOS_LOGS="$ANGELOS_HOME/logs"
export ANGELOS_CACHE="$ANGELOS_HOME/cache"
export ANGELOS_AI="$ANGELOS_HOME/ai-modules"

# === LOGGING SYSTEM ===
log() {
    local level="$1"
    local message="$2"
    local timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    local log_file="$ANGELOS_LOGS/system_$(date +%Y%m%d).log"
    
    # Ensure log directory exists
    mkdir -p "$ANGELOS_LOGS"
    
    echo "[$timestamp] [$level] $message" | tee -a "$log_file"
    
    # System notification for important events
    if [[ "$level" == "ERROR" || "$level" == "WARNING" ]]; then
        # Check for SUDO_USER or fallback to current user to send notification
        local active_user=${SUDO_USER:-$(whoami)}
        local user_id=$(id -u "$active_user")
        if command -v notify-send &>/dev/null && [ -n "$user_id" ]; then
            sudo -u "$active_user" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$user_id/bus" notify-send "Angel0s Control" "$message" --urgency=low 2>/dev/null || true
        fi
    fi
}

# === ERROR HANDLING ===
error_exit() {
    log "ERROR" "FATAL: $1"
    echo -e "\n\033[1;31mFATAL ERROR:\033[0m $1" >&2
    exit 1
}

# === SECURITY CHECKS ===
assert_root() {
    if [[ $EUID -ne 0 ]]; then
        error_exit "This operation requires root privileges. Please use 'sudo'."
    fi
}

check_system_health() {
    local health_issues=0
    
    # Check disk space
    local disk_usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
    if [[ $disk_usage -gt 90 ]]; then
        log "WARNING" "Disk usage is high: ${disk_usage}%"
        ((health_issues++))
    fi
    
    # Check RAM usage
    local ram_usage=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100}')
    if [[ $ram_usage -gt 85 ]]; then
        log "WARNING" "RAM usage is high: ${ram_usage}%"
        ((health_issues++))
    fi
    
    return $health_issues
}

# === SYSTEM METRICS ===
get_cpu_temp() {
    # Multiple methods for different hardware, more robust
    local temp="0"
    if [[ -f "/sys/class/thermal/thermal_zone0/temp" ]]; then
        temp=$(cat /sys/class/thermal/thermal_zone0/temp)
    elif [[ -f "/sys/class/hwmon/hwmon0/temp1_input" ]]; then
        temp=$(cat /sys/class/hwmon/hwmon0/temp1_input)
    fi
    
    if [[ "$temp" -gt "1000" ]]; then # Assume it's in millidegrees
        echo "$((temp / 1000))"
        return
    fi

    # Fallback to sensors command
    if command -v sensors &>/dev/null; then
        temp=$(sensors | grep -E "(Package id|Core [0-9]+)" | head -1 | grep -oE '[0-9]+\.[0-9]+' | cut -d. -f1)
        echo "${temp:-0}"
        return
    fi
    
    echo "0"
}

get_cpu_load() {
    # Returns CPU load percentage based on /proc/stat for better accuracy
    local stat1_line
    stat1_line=$(grep '^cpu ' /proc/stat)
    sleep 1
    local stat2_line
    stat2_line=$(grep '^cpu ' /proc/stat)
    
    local stat1_arr=($stat1_line)
    local stat2_arr=($stat2_line)

    # user, nice, system, idle, iowait, irq, softirq, steal, guest, guest_nice
    # Indices start from 1 for the values after the 'cpu' label
    local prev_idle=$((stat1_arr[4] + stat1_arr[5]))
    local idle=$((stat2_arr[4] + stat2_arr[5]))

    local prev_non_idle=$((stat1_arr[1] + stat1_arr[2] + stat1_arr[3] + stat1_arr[6] + stat1_arr[7] + stat1_arr[8]))
    local non_idle=$((stat2_arr[1] + stat2_arr[2] + stat2_arr[3] + stat2_arr[6] + stat2_arr[7] + stat2_arr[8]))

    local prev_total=$((prev_idle + prev_non_idle))
    local total=$((idle + non_idle))

    local total_diff=$((total - prev_total))
    local idle_diff=$((idle - prev_idle))

    # Using awk for floating point calculation
    local load
    load=$(awk "BEGIN {if ($total_diff > 0) printf \"%.0f\", 100 * ($total_diff - $idle_diff) / $total_diff; else print 0}")
    echo "${load:-0}"
}

get_power_source() {
    # Detect power source (AC/Battery)
    if command -v upower &>/dev/null; then
        if upower -i $(upower -e | grep 'BAT') | grep -q "state: *discharging"; then
            echo "BATTERY"
        else
            echo "AC"
        fi
    elif [[ -f "/sys/class/power_supply/AC/online" ]]; then
        if [[ $(cat /sys/class/power_supply/AC/online) -eq 1 ]]; then
            echo "AC"
        else
            echo "BATTERY"
        fi
    else
        echo "AC" # Assume AC if can't detect
    fi
}

# === CONFIGURATION MANAGEMENT ===
load_config() {
    local config_name="$1"
    local config_file="$ANGELOS_CONFIG/$config_name.conf"
    
    if [[ ! -f "$config_file" ]]; then
        # Create default configuration
        create_default_config "$config_name"
    fi
    
    # Load and validate config
    source "$config_file" 2>/dev/null || error_exit "Failed to load config file: $config_file"
}

create_default_config() {
    local config_name="$1"
    
    case "$config_name" in
        "system")
            cat > "$ANGELOS_CONFIG/system.conf" << 'CONFIGEOF'
# System Configuration
CPU_HIGH_THRESHOLD=80
CPU_NORMAL_THRESHOLD=30
THERMAL_HIGH_THRESHOLD=85
THERMAL_CRITICAL_THRESHOLD=95
MEMORY_HIGH_THRESHOLD=85
UPDATE_INTERVAL=5
CONFIGEOF
            ;;
        "applications")
            cat > "$ANGELOS_CONFIG/applications.conf" << 'CONFIGEOF'
# Applications Configuration
# Format: APP_NAME|PRIORITY|CATEGORY
chrome|MEDIUM|browser
firefox|MEDIUM|browser
spotify|LOW|media
discord|LOW|communication
docker|HIGH|development
code|HIGH|development
CONFIGEOF
            ;;
        "ai")
            cat > "$ANGELOS_CONFIG/ai.conf" << 'CONFIGEOF'
# AI Configuration
AI_ENABLED=true
AI_PROVIDER="gemini"
AI_MODEL="gemini-1.5-flash-latest"
AI_TEMPERATURE=0.7
AI_MAX_TOKENS=1000
AI_SYSTEM_PROMPT="You are a helpful system assistant for Angel0s Control Panel."
CONFIGEOF
            ;;
    esac
    log "INFO" "Created default config: $config_name.conf"
}

# === NOTIFICATION SYSTEM ===
send_notification() {
    local title="$1"
    local message="$2"
    local urgency="${3:-normal}"
    
    local active_user=${SUDO_USER:-$(whoami)}
    local user_id=$(id -u "$active_user")

    if command -v notify-send &>/dev/null && [ -n "$user_id" ]; then
        sudo -u "$active_user" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$user_id/bus" notify-send "$title" "$message" --urgency="$urgency" 2>/dev/null || true
    fi
}

# === BACKUP SYSTEM ===
create_backup() {
    local backup_type="$1"
    local backup_file="$ANGELOS_HOME/backups/backup_${backup_type}_$(date +%Y%m%d_%H%M%S).tar.gz"
    
    log "INFO" "Creating $backup_type backup..."
    
    tar -czf "$backup_file" \
        "$ANGELOS_CONFIG" \
        "$ANGELOS_LIB" \
        "$ANGELOS_BIN"/*.sh 2>/dev/null
    
    if [[ $? -eq 0 ]]; then
        log "INFO" "Backup created: $backup_file"
        echo "$backup_file"
    else
        log "ERROR" "Backup failed"
        return 1
    fi
}

# === AI INTEGRATION ===
initialize_ai() {
    load_config "ai"
    
    if [[ "$AI_ENABLED" != "true" ]]; then
        log "INFO" "AI module is disabled."
        return 1
    fi
    
    # Check for API keys
    if [[ ! -f "$ANGELOS_CONFIG/api_keys.json" ]]; then
        log "WARNING" "API keys file not found. AI features will be limited."
        # Create a placeholder file
        echo '{"gemini": "YOUR_API_KEY_HERE"}' > "$ANGELOS_CONFIG/api_keys.json"
        log "INFO" "Created placeholder api_keys.json. Please edit it."
        return 1
    fi
    
    # Load AI module based on provider
    local ai_module="$ANGELOS_AI/${AI_PROVIDER}.sh"
    if [[ -f "$ai_module" ]]; then
        source "$ai_module"
        log "INFO" "AI module loaded: $AI_PROVIDER"
        return 0
    else
        log "ERROR" "AI module not found: $ai_module"
        return 1
    fi
}

# === EXPORT FUNCTIONS ===
# Export all functions to be available in sourced scripts
export -f log
export -f error_exit
export -f assert_root
export -f check_system_health
export -f get_cpu_temp
export -f get_cpu_load
export -f get_power_source
export -f load_config
export -f create_default_config
export -f send_notification
export -f create_backup
export -f initialize_ai

# === STATE MANAGEMENT ===
set_system_state() {
    local state_name="$1"
    echo "$state_name" > "$ANGELOS_CACHE/current_mode.state"
}
export -f set_system_state

# === BTOP INTEGRATION ===
get_btop_summary() {
    if command -v btop &>/dev/null; then
        # Run btop for a very short duration and capture its output to a file
        # This is a bit of a hack, but it's one way to get its formatted output
        # A better long-term solution would be if btop had a non-interactive summary mode.
        # For now, we'll simulate a quick "snapshot".
        # This is complex to get right, so we'll use a simpler placeholder for now
        # and recommend the user to run btop directly.
        
        # Simple placeholder that gets key metrics:
        local cpu_usage
        cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{printf "%.1f%%", $2 + $4}')
        local mem_usage
        mem_usage=$(free -m | grep Mem | awk '{printf "%.0f%%", $3/$2*100}')
        local temp
        temp=$(get_cpu_temp)
        
        echo -e "CPU: ${cpu_usage} | MEM: ${mem_usage} | TEMP: ${temp}°C"
    else
        echo "btop not found. Install for full summary."
    fi
}
export -f get_btop_summary
