#!/bin/bash
#
# angelos-ai-control/install/generate_config.sh
#
# This script generates a machine-specific configuration file (config/machine.json)
# based on the detected environment. This allows for hardware-adaptive behavior.
#

# Source the utility library to get access to logging and helper functions
# This script is intended to be run by install.sh after lib is setup.
if [ -z "$PROJECT_ROOT" ]; then
    echo "ERROR: PROJECT_ROOT is not set. This script should be run from the project root or by install.sh." >&2
    exit 1
fi
source "$PROJECT_ROOT/lib/load_lib.sh"

log "Generating machine-specific configuration (config/machine.json)..."

# Ensure jq is available for JSON processing
assert_command "jq" "jq is essential for config generation." 1

# Run environment detection
log "Running environment detection..."
DETECTED_ENV_JSON=$(bash "$PROJECT_ROOT/install/detect_env.sh")
if [ $? -ne 0 ]; then
    error "Environment detection failed. Cannot generate config." 1
fi

# Parse detected environment data
eval "$(echo "$DETECTED_ENV_JSON" | jq -r 'to_entries | .[] | "\(.key)=\"\(.value)\"" )"

# --- Default Values (to be overridden based on detection) ---
MACHINE_CONF_PATH="$CONFIG_DIR/machine.json"

# Core profile mappings
DEFAULT_S76_PROFILE_MAPPING='{"performance":"performance", "balanced":"balanced", "battery":"battery"}'
DEFAULT_PPD_PROFILE_MAPPING='{"performance":"performance", "balanced":"balanced", "battery":"power-saver"}' # PPD uses 'power-saver'

# Default governors
DEFAULT_CPU_GOVERNOR_PERFORMANCE="performance"
DEFAULT_CPU_GOVERNOR_BALANCED="schedutil"
DEFAULT_CPU_GOVERNOR_POWERSAVE="powersave"

# I/O Scheduler (SSD optimization)
DEFAULT_IO_SCHEDULER="mq-deadline" # Good for modern SSDs

# VM Tuning
DEFAULT_VM_SWAPPINESS_PERFORMANCE="15" # Less swapping for dev
DEFAULT_VM_SWAPPINESS_BALANCED="60"
DEFAULT_VM_SWAPPINESS_POWERSAVE="100" # More aggressive swapping for battery
DEFAULT_VFS_CACHE_PRESSURE_PERFORMANCE="50" # Keep more in RAM
DEFAULT_VFS_CACHE_PRESSURE_BALANCED="100"
DEFAULT_VFS_CACHE_PRESSURE_POWERSAVE="150" # Clear VFS cache aggressively

# Thermal Management
DEFAULT_THERMAL_ZONE_PATH="/sys/class/thermal/thermal_zone2/temp" # Fallback if specific one not found
DEFAULT_THERMAL_HIGH_THRESHOLD="90" # Degrees Celsius
CPU_TURBO_BOOST_CONTROL_PATH="/sys/devices/system/cpu/intel_pstate/no_turbo"

# --- Build the config based on detection ---
jq -n \
    --arg os_id "$os_id" \
    --arg os_version "$os_version" \
    --arg cpu_vendor_id "$cpu_vendor_id" \
    --arg has_battery "$has_battery" \
    --arg is_macbook_air "$is_macbook_air" \
    --arg has_system76_power "$has_system76_power" \
    --arg has_power_profiles_daemon "$has_power_profiles_daemon" \
    --arg has_cpupower "$has_cpupower" \
    --arg has_acpi "$has_acpi" \
    --arg has_jq "$has_jq" \
    --arg has_notify_send "$has_notify_send" \
    --arg has_sensors "$has_sensors" \
    --arg has_xdotool "$has_xdotool" \
    --arg has_xprintidle "$has_xprintidle" \
    --arg default_io_scheduler "$DEFAULT_IO_SCHEDULER" \
    --arg default_thermal_zone_path "$DEFAULT_THERMAL_ZONE_PATH" \
    --arg default_thermal_high_threshold "$DEFAULT_THERMAL_HIGH_THRESHOLD" \
    --arg cpu_turbo_boost_control_path "$CPU_TURBO_BOOST_CONTROL_PATH" \
'{ 
    "system_info": {
        "os_id": $os_id,
        "os_version": $os_version,
        "cpu_vendor_id": $cpu_vendor_id,
        "has_battery": ($has_battery | fromjson),
        "is_macbook_air": ($is_macbook_air | fromjson)
    },
    "tool_availability": {
        "has_system76_power": ($has_system76_power | fromjson),
        "has_power_profiles_daemon": ($has_power_profiles_daemon | fromjson),
        "has_cpupower": ($has_cpupower | fromjson),
        "has_acpi": ($has_acpi | fromjson),
        "has_jq": ($has_jq | fromjson),
        "has_notify_send": ($has_notify_send | fromjson),
        "has_sensors": ($has_sensors | fromjson),
        "has_xdotool": ($has_xdotool | fromjson),
        "has_xprintidle": ($has_xprintidle | fromjson)
    },
    "performance_tuning": {
        "cpu_governor": {
            "performance": "'"$DEFAULT_CPU_GOVERNOR_PERFORMANCE"'",
            "balanced": "'"$DEFAULT_CPU_GOVERNOR_BALANCED"'",
            "battery": "'"$DEFAULT_CPU_GOVERNOR_POWERSAVE"'"
        },
        "s76_profile_mapping": ('"$DEFAULT_S76_PROFILE_MAPPING"' | fromjson),
        "ppd_profile_mapping": ('"$DEFAULT_PPD_PROFILE_MAPPING"' | fromjson),
        "io_scheduler": $default_io_scheduler,
        "vm_swappiness": {
            "performance": "'"$DEFAULT_VM_SWAPPINESS_PERFORMANCE"'",
            "balanced": "'"$DEFAULT_VM_SWAPPINESS_BALANCED"'",
            "battery": "'"$DEFAULT_VM_SWAPPINESS_POWERSAVE"'"
        },
        "vm_vfs_cache_pressure": {
            "performance": "'"$DEFAULT_VFS_CACHE_PRESSURE_PERFORMANCE"'",
            "balanced": "'"$DEFAULT_VFS_CACHE_PRESSURE_BALANCED"'",
            "battery": "'"$DEFAULT_VFS_CACHE_PRESSURE_POWERSAVE"'"
        },
        "thermal_zone_path": $default_thermal_zone_path,
        "thermal_high_threshold": ($default_thermal_high_threshold | tonumber),
        "cpu_turbo_boost_control_path": $cpu_turbo_boost_control_path
    },
    "ai_features": {
        "xdotool_enabled": ($has_xdotool | fromjson),
        "xprintidle_enabled": ($has_xprintidle | fromjson)
    }
}' > "$MACHINE_CONF_PATH"

if [ $? -eq 0 ]; then
    success "Generated machine-specific configuration to $MACHINE_CONF_PATH"
else
    error "Failed to generate machine-specific configuration." 1
fi
