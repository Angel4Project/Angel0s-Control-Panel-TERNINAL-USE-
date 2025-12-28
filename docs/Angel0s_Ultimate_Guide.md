# Angel0s Control Panel v3.1 - The Ultimate Guide

Welcome to your upgraded, military-grade system control panel. This guide explains everything you need to know.

---

## 1. How to Launch the Control Panel

The system is designed for quick and easy access from your terminal.

**Primary Method:**
1.  Open a **new** terminal window.
2.  Type `b` and press Enter.

That's it. The dynamic control panel will appear.

**Alternative Commands:**
You can also use `sudo menu`, `angelos`, or `acp`. They all launch the same control panel.

---

## 2. Understanding the Dynamic Dashboard

The new dashboard gives you a live overview of your system's health:

```
┌───────────────────── LIVE SYSTEM STATUS ───────────────────┐
│ Mode: [1;31mFULL_POWER[0m   │ CPU:  15% │ Temp:  55°C │ Power: AC      │
└──────────────────────────────────────────────────────────┘
```

*   **Mode:** Shows the currently active performance profile. It's color-coded for clarity:
    *   [1;31mRED (FULL_POWER)[0m: Maximum performance.
    *   [1;33mYELLOW (NORMAL)[0m: Balanced, everyday use.
    *   [1;32mGREEN (POWER_SAVE)[0m: Maximum battery life.
*   **CPU:** The current CPU load percentage.
*   **Temp:** Your CPU core temperature.
*   **Power:** Whether you are connected to `AC` power or running on `BATTERY`.

---

## 3. The Menu Options

The menu is now organized into logical categories:

*   **PERFORMANCE PROFILES:** Switch between `Full Power`, `Normal`, and `Power Save`.
*   **SYSTEM OPERATIONS:** Run automated tasks like the `Smart Auto-Tune`, monitor resources, clear system caches, or create a backup of the control panel itself.
*   **AI ASSISTANT:** Get optimization advice or troubleshoot issues with the help of Gemini AI.
*   **EMERGENCY ACTIONS:** Safely reboot, shut down, or kill all your running applications. **Use with caution.**
*   **CONFIG & HELP:** Edit configuration files or view this guide again.

---

## 4. How to Customize Your System

You can fine-tune almost every aspect of the control panel by editing simple text files located in `~/.angelos-control/config/`.

### Key Configuration Files:

1.  **`system.conf`**:
    *   **Purpose:** Control the thresholds for the `Smart Auto-Tune` mode.
    *   **What you can change:** `CPU_HIGH_THRESHOLD`, `THERMAL_HIGH_THRESHOLD`, etc. For example, lower the thermal threshold if you want the system to cool down sooner.

2.  **`applications.conf`**:
    *   **Purpose:** Manage which applications are considered "high priority" or "low priority". This is mainly for future AI features but is good to maintain.
    *   **Format:** `application_name|PRIORITY|CATEGORY`

3.  **`ai.conf` & `api_keys.json`**:
    *   **Purpose:** Manage the AI Assistant.
    *   `ai.conf`: Enable/disable the AI, choose the provider (e.g., "gemini"), and select the specific model (e.g., "gemini-1.5-flash-latest").
    *   `api_keys.json`: **This is where you must place your API key.** The system will not work without it if AI is enabled.

---

This system is now fully repaired, significantly upgraded, and documented. Enjoy your new professional control panel!
