# 🚀 Angel0s Control Panel v4.0

**An advanced, AI-powered, terminal-based system control panel for Linux power users, designed for performance, portability, and a superior user experience.**

This project provides a centralized, military-grade framework to manage system performance profiles, monitor resources, and leverage AI for optimization and troubleshooting, all from a beautiful and dynamic terminal interface.

![image](https://user-images.githubusercontent.com/12345/67890.png)  
*(Screenshot placeholder - to be replaced with an actual screenshot of the new BTOP-enhanced UI)*

---

## ✨ Core Features

*   **Dynamic Live Dashboard:** The main menu isn't just a list of commands; it's a live dashboard showing real-time CPU load, temperature, power source, and the currently active performance profile, color-coded for instant recognition.
*   **BTOP Integration:** A stunning real-time preview of your system's resources is built directly into the main dashboard, with an option to launch the full `btop` monitor with a single keystroke.
*   **Portable & Self-Contained:** The entire system lives in a single directory (`~/.angelos-control`). It can be easily backed up, restored, or moved to another machine. The included installer handles all dependencies and path configurations automatically.
*   **Performance Profiles:**
    *   **🔥 Full Power:** Unleashes your system's full potential for compiling, rendering, or gaming.
    *   **⚙️ Normal:** A balanced profile for everyday tasks.
    *   **🌿 Power Save:** Maximizes battery life by tuning system parameters and limiting CPU performance.
*   **AI-Powered Assistance:**
    *   **Smart Auto-Tune:** An AI-managed mode that analyzes system state and automatically selects the best performance profile.
    *   **Optimization Advice:** Get specific, actionable recommendations from Gemini AI on how to improve your system's performance.
    *   **AI Troubleshooter:** Describe an issue in plain language and get a step-by-step solution from the AI.
*   **Military-Grade Architecture:** Built on a robust core library, with centralized configuration, logging, backups, and a modular design that's ready for future expansion.

---

## 🔧 Installation

Getting started is simple. The universal installer handles dependencies and configuration for you.

1.  **Clone the repository:**
    ```bash
    git clone <your-github-repo-url> angelos-control
    cd angelos-control
    ```

2.  **Run the installer:**
    ```bash
    chmod +x install.sh
    sudo ./install.sh
    ```
    The script will copy the project to `~/.angelos-control`, install dependencies like `btop`, `jq`, and `figlet`, and set up global commands.

3.  **Launch the panel:**
    Open a **new terminal** and simply type:
    ```bash
    b
    ```

---

## ⚙️ How to Use & Customize

*   **Launch:** Use the `b` command (or `angelos`, `acp`, `sudo menu`) to open the control panel.
*   **Navigate:** Use the number keys to select options from the menu.
*   **Customize:** All configuration is done via simple text files in `~/.angelos-control/config/`.
    *   `system.conf`: Tweak thresholds for the AI Smart Auto-Tune.
    *   `ai.conf`: Change your AI provider, model, or system prompt.
    *   `api_keys.json`: **(IMPORTANT)** This is where you must add your API key for the AI features to work.

---

## 🌍 Project Location & Portability

*   **Where are the files?** Everything is located in one place: `~/.angelos-control`. This makes it easy to find, edit, and back up.
*   **Moving to a new computer?** Simply copy the `~/.angelos-control` directory to your new machine and run the `install.sh` script again. All your configurations will be preserved.

This project is built to be powerful, beautiful, and yours to command. Enjoy the control!
