# Angelos AI Control - Installation Guide

This guide provides comprehensive instructions for installing and setting up the **Angelos AI Control** framework on your Linux system. The installer is designed to be intelligent and hardware-adaptive, ensuring a smooth and optimized setup.

---

## 1. Prerequisites

Before running the installer, ensure you have:

*   **Internet Connection:** Required to download dependencies.
*   **`git`:** To clone the repository (if you obtained the files via git).
    ```bash
    # For Debian/Ubuntu/Pop!_OS:
    sudo apt update && sudo apt install -y git
    # For Arch-based systems:
    sudo pacman -Sy --noconfirm git
    ```
*   **Basic System Tools:** `sudo`, `bash`, `coreutils` (usually pre-installed).

---

## 2. Obtain the Software

If you received the `angelos-ai-control` directory directly, skip to Step 3.
Otherwise, clone the repository (replace `<repository_url>` with the actual URL):

```bash
git clone <repository_url> angelos-ai-control
cd angelos-ai-control
```

---

## 3. Configure LLM API Keys & Ollama (for AI Assistant)

The **AI Assistant** supports multiple Large Language Models (LLMs). You can configure one or many. The system will prioritize them based on the `model_priority` list in your configuration.

All API keys can be set either as **environment variables** (recommended for security) or in a **central JSON configuration file**.

### Option A: Environment Variables (Recommended for security and precedence)

For each provider you wish to use, set the corresponding environment variable in your shell's configuration file (e.g., `~/.bashrc`, `~/.zshrc`).

```bash
# Example for Gemini:
echo 'export GEMINI_API_KEY="YOUR_GEMINI_API_KEY_HERE"' >> ~/.bashrc

# Example for OpenAI:
echo 'export OPENAI_API_KEY="YOUR_OPENAI_API_KEY_HERE"' >> ~/.bashrc

# Example for Anthropic:
echo 'export ANTHROPIC_API_KEY="YOUR_ANTHROPIC_API_KEY_HERE"' >> ~/.bashrc

# Example for Hugging Face (HF_API_TOKEN is common):
echo 'export HF_API_TOKEN="YOUR_HF_API_TOKEN_HERE"' >> ~/.bashrc

# Example for NVIDIA NIM:
echo 'export NVIDIA_API_KEY="YOUR_NVIDIA_API_KEY_HERE"' >> ~/.bashrc

# ... and so on for other providers.
```
**Remember to `source ~/.bashrc` (or `~/.zshrc`) after adding these lines to apply changes.**

### Option B: Central JSON Configuration File (`config/llm_api_keys.json`)

You can create a file `angelos-ai-control/config/llm_api_keys.json` with all your API keys. This is less secure than environment variables if the file is not properly protected.

```json
{
  "GEMINI_API_KEY": "YOUR_GEMINI_API_KEY_HERE",
  "OPENAI_API_KEY": "YOUR_OPENAI_API_KEY_HERE",
  "ANTHROPIC_API_KEY": "YOUR_ANTHROPIC_API_KEY_HERE",
  "HF_API_TOKEN": "YOUR_HF_API_TOKEN_HERE",
  "NVIDIA_API_KEY": "YOUR_NVIDIA_API_KEY_HERE",
  "OLLAMA_BASE_URL": "http://localhost:11434",
  "OLLAMA_DEFAULT_MODEL": "llama2",
  "model_priority": [
    "gemini:gemini-pro",
    "openai:gpt-3.5-turbo",
    "ollama:llama2",
    "hf:mistralai/Mistral-7B-Instruct-v0.2",
    "nvidia:mixtral_8x7b_instruct"
  ]
}
```
**Remember to replace `YOUR_..._KEY_HERE` with your actual keys.**
**For security, ensure this file has restrictive permissions:** `chmod 600 angelos-ai-control/config/llm_api_keys.json`.

### Ollama Integration (Local/Cloud Models)

To use Ollama models:

1.  **Install Ollama:** Follow the instructions on the [Ollama website](https://ollama.ai/download).
2.  **Download Models:** Pull your desired models (e.g., `ollama pull llama2`).
3.  **Configure Base URL (Optional):** If your Ollama server is not running on `http://localhost:11434`, set `OLLAMA_BASE_URL` in your environment variables or `llm_api_keys.json`.
4.  **Model Priority:** Add your Ollama models to the `model_priority` list in `llm_api_keys.json` (e.g., `"ollama:llama2"`). The AI assistant will automatically discover available Ollama models if the server is running.

---

## 4. Run the Installer

The `install.sh` script handles everything else automatically:

*   Detects your operating system and available tools.
*   Installs necessary system dependencies (e.g., `jq`, `cpuprequtils`, `python3-pip`, `xdotool`).
*   Installs Python dependencies for the AI assistant (e.g., `google-generativeai`, `openai`, `anthropic`, `ollama`, `huggingface_hub`, `requests`).
*   Generates a machine-specific configuration (`config/machine.json`).
*   Sets up `sudoers` and `polkit` rules for password-less execution of system commands.
*   Creates symbolic links for all commands in `/usr/local/bin`.
*   Adds a convenient `b` alias to your `~/.bashrc` to launch the main menu.
*   Creates a desktop launcher for the control panel menu.

**Navigate to the `angelos-ai-control` directory and run the installer with `sudo`:**

```bash
cd /path/to/angelos-ai-control # (e.g., cd ~/angelos-ai-control)
sudo ./install.sh
```

The installer will prompt you for your username to configure permissions correctly.

---

## 5. Post-Installation Steps

1.  **New Terminal Session:** To ensure the `b` alias and new commands are available, open a **new terminal session** or run:
    ```bash
    source ~/.bashrc # Or source ~/.zshrc if you use Zsh
    ```
2.  **Verify Alias:** Test the main control panel:
    ```bash
    b
    ```
    You should see the interactive menu. Select an option (e.g., `2` for Normal Mode). You should see the script execute and log its actions.

3.  **Verify AI Assistant:**
    ```bash
    ai-assist
    ```
    You should see the AI assistant prompt. Try asking it something like "What is my current CPU temperature?".

---

## 6. Troubleshooting

*   **"Command not found" / "Permission denied":**
    *   Ensure you ran `sudo ./install.sh`.
    *   Open a **new terminal session** after installation.
    *   Check `/usr/local/bin` for symlinks: `ls -l /usr/local/bin/full-power`.
    *   Verify `sudoers` file: `sudo cat /etc/sudoers.d/99-angelos-ai-control`.
*   **"Error: No active LLM providers..." or AI Assistant not responding:**
    *   Ensure you followed Step 3 correctly and set at least one API key or configured Ollama.
    *   Verify your API keys are correct.
    *   If using Ollama, ensure the Ollama server is running and models are downloaded (`ollama list`).
    *   Check `angelos-ai-control/logs/system-modes.log` for Python errors.
*   **Commands not working or unexpected behavior:**
    *   Check the log file: `cat /path/to/angelos-ai-control/logs/system-modes.log`.
    *   Refer to `config/machine.json` to see how your system was detected.
*   **Python package installation errors:** Ensure `python3-pip` (apt) or `python-pip` (pacman) was installed correctly.

---

## 7. Uninstallation

To remove the framework, run the `uninstall.sh` script with `sudo`:

```bash
cd /path/to/angelos-ai-control # (e.g., cd ~/angelos-ai-control)
sudo ./uninstall.sh
```
The uninstaller will prompt you for confirmation to remove the project directory itself.