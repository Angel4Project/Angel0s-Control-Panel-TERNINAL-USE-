#!/bin/bash
#
# angelos-ai-control/install/detect_env.sh
#
# This script detects the system's environment (OS, hardware, available tools)
# and outputs a JSON object containing all the detected information.
# This information is used by generate_config.sh to create machine-specific
# configurations.
#

# --- Helpers for JSON output ---
json_start() { echo -n "{" ; }
json_end() { echo "}" ; }
json_pair() { echo -n "\"$1\": \"$2\"" ; }
json_bool() { echo -n "\"$1\": $([ "$2" = "true" ] && echo "true" || echo "false")" ; }
json_sep() { echo -n "," ; }

# --- Dependency Check ---
# Only essential tools for detection itself are checked here.
# Full dependency check happens in install.sh.
assert_cmd() {
    if ! command -v "$1" &> /dev/null; then
        echo "ERROR: Required command '$1' not found. Exiting detect_env.sh." >&2
        exit 1
    fi
}
assert_cmd "lsb_release" # common for many distros
assert_cmd "grep"
assert_cmd "awk"
assert_cmd "sed"
assert_cmd "uname"
assert_cmd "lscpu"
assert_cmd "lsusb"
assert_cmd "cat"
assert_cmd "command"
assert_cmd "find"

# --- Main Detection Logic ---
json_start

# --- 1. OS Detection ---
OS_ID=$(lsb_release -is 2>/dev/null || echo "Unknown")
OS_VERSION=$(lsb_release -rs 2>/dev/null || echo "Unknown")
OS_RELEASE=$(lsb_release -cs 2>/dev/null || echo "Unknown")
json_pair "os_id" "$OS_ID"
json_sep
json_pair "os_version" "$OS_VERSION"
json_sep
json_pair "os_release" "$OS_RELEASE"
json_sep

# --- 2. Hardware Detection ---
# CPU Vendor
CPU_VENDOR_ID=$(lscpu | grep "Vendor ID" | awk '{print $3}')
json_pair "cpu_vendor_id" "$CPU_VENDOR_ID"
json_sep

# System Type (Laptop vs. Desktop) - heuristic
HAS_BATTERY="false"
if find /sys/class/power_supply/BAT* -maxdepth 0 2>/dev/null; then
    HAS_BATTERY="true"
fi
json_bool "has_battery" "$HAS_BATTERY"
json_sep

# Is it a known Apple machine (from user's prompt)?
IS_MACBOOK_AIR="false"
if grep -q "MacBookAir" /sys/class/dmi/id/product_name 2>/dev/null; then
    IS_MACBOOK_AIR="true"
fi
json_bool "is_macbook_air" "$IS_MACBOOK_AIR"
json_sep

# --- 3. Tool Availability ---
# system76-power
HAS_S76_POWER="false"
if command -v system76-power &> /dev/null; then
    HAS_S76_POWER="true"
fi
json_bool "has_system76_power" "$HAS_S76_POWER"
json_sep

# power-profiles-daemon (common on newer Ubuntus/Fedora)
HAS_PPD="false"
if systemctl is-active --quiet power-profiles-daemon.service &> /dev/null; then
    HAS_PPD="true"
fi
json_bool "has_power_profiles_daemon" "$HAS_PPD"
json_sep

# cpupower
HAS_CPUPOWER="false"
if command -v cpupower &> /dev/null; then
    HAS_CPUPOWER="true"
fi
json_bool "has_cpupower" "$HAS_CPUPOWER"
json_sep

# acpi
HAS_ACPI="false"
if command -v acpi &> /dev/null; then
    HAS_ACPI="true"
fi
json_bool "has_acpi" "$HAS_ACPI"
json_sep

# jq
HAS_JQ="false"
if command -v jq &> /dev/null; then
    HAS_JQ="true"
fi
json_bool "has_jq" "$HAS_JQ"
json_sep

# notify-send
HAS_NOTIFY_SEND="false"
if command -v notify-send &> /dev/null; then
    HAS_NOTIFY_SEND="true"
fi
json_bool "has_notify_send" "$HAS_NOTIFY_SEND"
json_sep

# sensors (lm-sensors)
HAS_SENSORS="false"
if command -v sensors &> /dev/null; then
    HAS_SENSORS="true"
fi
json_bool "has_sensors" "$HAS_SENSORS"
json_sep

# xdotool (for advanced AI/Smart Auto)
HAS_XDOTTOOL="false"
if command -v xdotool &> /dev/null; then
    HAS_XDOTTOOL="true"
fi
json_bool "has_xdotool" "$HAS_XDOTTOOL"
json_sep

# xprintidle (for advanced AI/Smart Auto)
HAS_XPRINTIDLE="false"
if command -v xprintidle &> /dev/null; then
    HAS_XPRINTIDLE="true"
fi
json_bool "has_xprintidle" "$HAS_XPRINTIDLE"

json_end
