#!/bin/bash
# Angel0s Control Panel - Main Menu v3.2 (Stable + BTOP Launch)

# This script needs to find the core library relative to its own location
CORE_LIB_PATH="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/core.sh"
if [[ -f "$CORE_LIB_PATH" ]]; then
    source "$CORE_LIB_PATH"
else
    echo "FATAL ERROR: Core library not found. Exiting."
    exit 1
fi

# Initialize
check_system_health
initialize_ai

# Dynamic display based on system state
show_header() {
    clear
    local current_mode
    current_mode=$(cat "$ANGELOS_CACHE/current_mode.state" 2>/dev/null || echo "normal")
    local cpu_temp
    cpu_temp=$(get_cpu_temp)
    local cpu_load
    cpu_load=$(get_cpu_load)
    local power
    power=$(get_power_source)
    local health_status="✅ OK"
    check_system_health || health_status="⚠️ CHECK"
    
    local mode_color="\033[1;33m" # Yellow
    if [[ "$current_mode" == "full_power" ]]; then mode_color="\033[1;31m"; fi # Red
    if [[ "$current_mode" == "power_save" ]]; then mode_color="\033[1;32m"; fi # Green

    echo -e "\033[1;36m"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║     🚀 Angel0s System Control Panel v3.2 (Stable)           ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "\033[0m"
    echo -e "\033[1;33m┌───────────────────── LIVE SYSTEM STATUS ───────────────────┐\033[0m"
    printf "│ Mode: %-18s │ CPU: %3s%% │ Temp: %3s°C │ Power: %-7s │\n" \
        "$(echo -e ${mode_color}${current_mode^^}${COLOR_NC})" "$cpu_load" "$cpu_temp" "$power"
    echo -e "\033[1;33m└──────────────────────────────────────────────────────────┘\033[0m"
    echo
}

show_menu() {
    echo -e "\033[1;32m【 PERFORMANCE PROFILES 】\033[0m"
    echo " 1) 🔥 Full Power          (Max Performance)"
    echo " 2) ⚙️  Normal              (Balanced Default)"
    echo " 3) 🌿 Power Save          (Maximize Battery)"
    
    echo -e "\n\033[1;35m【 SYSTEM OPERATIONS 】\033[0m"
    echo " 4) 🧠 Smart Auto-Tune     (AI-Managed)"
    echo " 5) 📊 Launch BTOP Monitor (Full Resource Monitor)"
    echo " 6) 🗃️  Clear Caches        (Free up RAM)"
    echo " 7) 💾 Create Backup       (Archive System)"
    
    echo -e "\n\033[1;36m【 AI ASSISTANT 】\033[0m"
    echo " 8) 🤖 Optimization Advice"
    echo " 9) 🔍 Troubleshoot Issue"
    
    echo -e "\n\033[1;31m【 EMERGENCY ACTIONS 】\033[0m"
    echo "12) ☠️  Kill All User Apps"
    echo "13) 🔄 Safe Reboot"
    echo "14) ⏻  Safe Shutdown"
    
    echo -e "\n\033[1;37m【 CONFIG & HELP 】\033[0m"
    echo "15) ⚙️  Edit Config"
    echo "17) ❓ Help"
    
    echo -e "\n\033[1;33m q) 🚪 Exit\033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
}

# (The mode implementation functions are IN this script as before for stability)
full_power_mode() { assert_root; log "INFO" "Activating Full Power Mode"; set_system_state "full_power"; echo "performance" | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null 2>&1; sudo sysctl -w vm.swappiness=10 > /dev/null 2>&1; sudo sysctl -w vm.vfs_cache_pressure=50 > /dev/null 2>&1; send_notification "Full Power Mode" "Max performance enabled" "critical"; }
normal_mode() { assert_root; log "INFO" "Activating Normal Mode"; set_system_state "normal"; echo "ondemand" | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null 2>&1; sudo sysctl -w vm.swappiness=60 > /dev/null 2>&1; sudo sysctl -w vm.vfs_cache_pressure=100 > /dev/null 2>&1; send_notification "Normal Mode" "Balanced profile restored"; }
power_save_mode() { assert_root; log "INFO" "Activating Power Save Mode"; set_system_state "power_save"; echo "powersave" | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null 2>&1; sudo sysctl -w vm.swappiness=20 > /dev/null 2>&1; sudo sysctl -w vm.vfs_cache_pressure=150 > /dev/null 2>&1; send_notification "Power Save Mode" "Battery optimization enabled"; }
smart_auto_mode() { log "INFO" "Activating AI Smart Mode"; local cpu_load; cpu_load=$(get_cpu_load); local cpu_temp; cpu_temp=$(get_cpu_temp); local power_source; power_source=$(get_power_source); echo -e "\n🧠 AI Analyzing..."; if [[ "$cpu_temp" -gt 80 ]]; then echo "⚠️ High temp -> Power Save"; power_save_mode; elif [[ "$power_source" == "BATTERY" ]]; then echo "🔋 On Battery -> Power Save"; power_save_mode; elif [[ "$cpu_load" -gt 70 ]]; then echo "⚡ High Load -> Full Power"; full_power_mode; else echo "✅ System Optimal -> Normal"; normal_mode; fi; }

main() {
    while true; do
        show_header
        show_menu
        read -p "Select option: " choice
        case "$choice" in
            1) full_power_mode ;;
            2) normal_mode ;;
            3) power_save_mode ;;
            4) smart_auto_mode ;;
            5) if command -v btop &>/dev/null; then btop; else echo "btop not installed. Please install it."; fi ;;
            6) sudo sync && echo 3 | sudo tee /proc/sys/vm/drop_caches >/dev/null && send_notification "Cache Cleared" "System RAM caches freed." ;;
            7) create_backup "manual" ;;
            8) echo -e "\n🤖 AI Advice:\n"; get_optimization_advice ;; 
            9) read -p "Describe issue: " issue; ai_troubleshoot "$issue" ;; 
            12) read -p "Kill all apps? (y/N): " c && [[ "$c" == "y" ]] && sudo pkill -9 -u "$USER" ;; 
            13) read -p "Reboot? (y/N): " c && [[ "$c" == "y" ]] && sudo reboot ;; 
            14) read -p "Shutdown? (y/N): " c && [[ "$c" == "y" ]] && sudo poweroff ;; 
            15) nano "$ANGELOS_CONFIG/system.conf" ;; 
            17) nano "$ANGELOS_HOME/docs/Angel0s_Ultimate_Guide.md" ;; 
            q|Q) echo -e "\n🚪 Exiting..."; exit 0 ;; 
            *) echo -e "\n❌ Invalid option." ;; 
        esac
        echo -e "\nPress Enter to continue..."
        read
    done
}

main "$@"