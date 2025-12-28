# Angelos AI Control - Intelligent System Management for Pop!_OS (and Linux)

## 🚀 Overview

**Angelos AI Control** is an advanced, AI-powered system management framework designed to optimize the performance, power consumption, and overall experience on your Linux machine, with a special focus on Pop!_OS and MacBook Air hardware.

Leveraging the power of multiple Large Language Models (LLMs), including Gemini, OpenAI (GPT), Anthropic (Claude), Ollama (local/cloud), Hugging Face, and NVIDIA NIM, this system allows you to:

*   **Switch between highly-tuned power profiles** (Full Power, Normal, Power Save).
*   **Automate profile switching** based on CPU load, temperature, battery status, and even idle time.
*   **Execute critical system actions** like reboot, shutdown, or killing all user processes safely.
*   **Interact with an AI assistant** directly from your terminal using natural language, asking for system insights or requesting actions. The assistant intelligently selects the best available LLM based on your configuration.

The framework is built with **portability, robustness, and hardware adaptivity** in mind, gracefully degrading features if certain tools or hardware components are not available on your system.

---

## ✨ Key Features

*   **Hardware-Adaptive Profiles:**
    *   **Full Power:** Maximizes CPU performance (governor, Turbo Boost), optimizes I/O scheduler (SSD), and tunes virtual memory (`swappiness`, `vfs_cache_pressure`) for intensive tasks. Also kills non-essential apps/services.
    *   **Normal Mode:** Restores balanced settings for everyday use.
    *   **Power Save:** Aggressively conserves battery by reducing CPU speed, adjusting VM settings, and optionally "pausing" heavy background applications.
*   **Intelligent Smart Auto Mode:** Dynamically switches profiles based on:
    *   **CPU Load:** High load -> Performance; Low load -> Power Save.
    *   **Battery Status:** Prioritizes power saving on battery, performance on AC.
    *   **Thermal Protection:** Automatically switches to "Normal Mode" if CPU temperature exceeds a safe threshold, protecting your hardware.
    *   **Idle Detection:** Switches to "Power Save" when the system is idle for a configurable period.
*   **Critical System Actions:**
    *   **Hard Reset:** Safe, confirmed system reboot.
    *   **Safe Shutdown:** Safe, confirmed system power-off.
    *   **Kill All User Processes:** Confirmed termination of all user-space applications (emergency cleanup).
*   **Advanced AI Command-Line Assistant (Powered by Multiple LLMs):**
    *   **Multi-Model Support (MCP - Multi-model Control Platform):** Connects to Gemini, OpenAI (GPT), Anthropic (Claude), Ollama (local/cloud models), Hugging Face Inference API, NVIDIA NIM, and more. Prioritizes models based on your configuration.
    *   **Natural Language Interaction:** Ask questions or request actions in plain English (or Hebrew!).
    *   **Context-Aware:** The AI understands your current system state (mode, battery, CPU temp, RAM usage) to provide relevant advice and actions.
    *   **Safe & Confirmed Actions:** The AI assistant explains its proposed commands and seeks your confirmation before execution.
    *   **"Free Only" Focus:** Prioritizes free-tier or open-source models, with clear guidance for API key setup.
*   **Robust & Portable Installer:**
    *   Detects your OS, hardware (CPU vendor, battery), and available tools.
    *   Generates a machine-specific configuration for optimal tuning.
    *   Handles dependencies, `sudoers`, `polkit` rules, and shell aliases with a single command.
*   **Modular Architecture:** Cleanly separated binaries, libraries, configurations, and AI components for easy extension and maintenance.

---

## ⚡ Quick Start

### 1. Installation

**To install Angelos AI Control, simply run the `install.sh` script with `sudo`:**

```bash
cd /path/to/angelos-ai-control # (e.g., cd ~/angelos-ai-control)
sudo ./install.sh
```
The installer will guide you through the process, detect your system, install dependencies, and set up everything required. Make sure to configure your LLM API keys before or during installation (see `INSTALL.md`).

### 2. Accessing the Control Panel

Once installed, you can access the main interactive control panel from any terminal using the alias `b`:

```bash
b
```
This will open a menu where you can select different system modes or launch the AI Assistant.

### 3. Launching the AI Assistant

From the control panel menu, select option `8` (🤖 AI Assistant). Alternatively, you can launch it directly from the terminal (after opening a new session or running `source ~/.bashrc`):

```bash
ai-assist
```

---

## 📖 Further Documentation

*   **`INSTALL.md`**: Detailed installation instructions, dependencies, and troubleshooting. Includes guidance for setting up API keys for multiple LLM providers.
*   **`AI_USAGE.md`**: Comprehensive guide on how to effectively use the AI Command-Line Assistant, including example prompts, multi-model selection, and safety features.
*   **`config/`**: Customize application lists, service rules, and threshold settings.

---

## 🛡️ Safety & Reliability

*   Built with strong emphasis on safety: `sudoers` and `polkit` for controlled elevated privileges.
*   Destructive actions (`kill-all`, `hard-reset`, `safe-shutdown`) require explicit user confirmation.
*   AI assistant actions are always explained and require user approval before execution.
*   Graceful fallback for unavailable tools and hardware.
*   **Multi-Model Fallback:** If your preferred LLM is unavailable, the AI assistant will intelligently try the next configured provider, ensuring continuous operation.

---
**Angelos AI Control - Empowering Your Linux Experience with Intelligence and Power.**