# Angelos AI Control - AI Assistant Usage Guide (Multi-LLM Enabled)

The Angelos AI Assistant is a powerful, multi-model tool integrated into your system management framework, allowing you to interact with your system using natural language. This guide will help you understand its expanded capabilities, how to use it effectively, its advanced configuration, and its built-in safety mechanisms.

---

## 1. Launching the AI Assistant

You can launch the AI Assistant in two ways:

### A. From the Control Panel Menu (Recommended for quick access)

1.  Open your terminal.
2.  Type `b` and press Enter to launch the Angelos Control Panel menu.
3.  Select option `8` (🤖 AI Assistant) and press Enter.

### B. Directly from the Terminal

Once installed (and after opening a new terminal session or running `source ~/.bashrc`), you can launch the AI Assistant directly:

```bash
ai-assist
```

### C. Direct Query (for scripting or single questions)

You can also pass a direct query to the assistant for a one-off interaction without entering the interactive loop:

```bash
ai-assist --query "What is my current CPU temperature?"
```

---

## 2. Interacting with the AI Assistant

The AI Assistant is context-aware and can interpret natural language commands and questions. It provides explanations and seeks confirmation before performing any system-modifying actions.

### A. Asking Questions (Context-Aware)

You can ask about your system's current state or general information. The assistant gathers real-time data on:
*   Current power mode (Full Power, Normal, Power Save)
*   Power source (AC or Battery)
*   Current CPU load (%)
*   Current CPU temperature (°C)
*   RAM usage (MB)
*   Available tools (e.g., `system76-power`, `acpi`)
*   OS information

Use queries like:
*   "What mode am I in?"
*   "What is my CPU temperature?"
*   "Am I on battery or AC power?"
*   "How much RAM is in use?"
*   "Why is my system slow?"
*   "Tell me about the power save mode."

### B. Requesting Actions

You can request the AI to perform system management actions. The AI will translate your request into a specific system command:

*   "Optimize my system for coding." (Likely switches to Full Power)
*   "Switch to normal mode."
*   "Put the system in power save."
*   "Reboot my computer safely."
*   "Shut down the system right now."
*   "Clean up my processes."
*   "I need more performance for a VM."

### C. Exiting the Assistant

To exit the interactive AI Assistant, simply type `exit` and press Enter.

---

## 3. Multi-Model Control Platform (MCP) - How it Works

The Angelos AI Assistant supports integration with multiple Large Language Models (LLMs) from various providers. This provides flexibility, redundancy, and allows you to leverage the strengths of different models.

### A. Supported Providers:

*   **Google Gemini:** `gemini:gemini-pro`, etc.
*   **OpenAI:** `openai:gpt-3.5-turbo`, `openai:gpt-4`, etc.
*   **Anthropic:** `anthropic:claude-3-haiku-20240307`, `anthropic:claude-3-opus-20240229`, etc.
*   **Ollama:** `ollama:llama2`, `ollama:mistral`, etc. (Requires local or remote Ollama server)
*   **Hugging Face:** `hf:mistralai/Mistral-7B-Instruct-v0.2`, etc. (via Inference API)
*   **NVIDIA NIM:** `nvidia:mixtral_8x7b_instruct`, etc. (Requires NVIDIA API key and access to NIM models)
*   **OpenRouter, Perplexity:** These can often be accessed via OpenAI-compatible APIs or their specific clients (can be added following the same pattern).

### B. Model Prioritization:

The AI Assistant will attempt to use LLM providers in the order defined in your `llm_api_keys.json` file's `model_priority` list.

Example `model_priority` (from `angelos-ai-control/config/llm_api_keys.json`):
```json
  "model_priority": [
    "gemini:gemini-pro",              // Tries Gemini first
    "openai:gpt-3.5-turbo",           // If Gemini fails, tries OpenAI
    "ollama:llama2",                  // If OpenAI fails, tries local Ollama
    "hf:mistralai/Mistral-7B-Instruct-v0.2" // If Ollama fails, tries Hugging Face
  ]
```
This ensures that if your primary model (e.g., Gemini) is down or unavailable, the assistant will seamlessly try the next configured option, maximizing uptime and reliability.

### C. Ollama Integration:

If you have Ollama installed and running (local or cloud), the AI assistant will:
*   Automatically detect available models from your Ollama server.
*   Allow you to specify Ollama models in your `model_priority` list (e.g., `"ollama:llama2"`).
*   Provide a powerful option for local, privacy-focused AI assistance.

---

## 4. Safety First - ALWAYS!

The Angelos AI Assistant is designed with multiple layers of safety:

*   **Explain-Confirm-Execute:** No system-modifying command is run without your explicit approval. The AI explains *what* it wants to do and *why*.
*   **Transparent Commands:** You always see the exact shell command that will be executed.
*   **Script-Based Execution:** The AI itself does not directly modify system settings. It calls the vetted and hardened bash scripts in `angelos-ai-control/bin/`, which contain their own safety checks (e.g., `sudo` requirements, confirmations for destructive actions).
*   **LLM Persona:** The LLMs are instructed to act as expert system architects, prioritizing stability, safety, and providing clear explanations. They are designed to decline unsafe or ambiguous requests.
*   **No Direct Access to API Keys by LLMs:** Your API keys are managed locally by the Python script and are not exposed to the LLM during the interaction.
*   **Graceful Fallback:** If an LLM provider fails or is unavailable, the assistant will try the next one in your `model_priority` list, ensuring resilience.

**ALWAYS review the explanation and the proposed command before confirming execution, especially for critical actions like rebooting or killing processes.** If you are unsure, cancel the action (`N`) and rephrase your query.

---

**Example Session:**

```
--------------------------------------------------
🤖 Angelos AI Assistant (Type 'exit' to quit)
   Type 'help' for available commands.
--------------------------------------------------

You: optimize my system for coding
AI: Querying gemini:gemini-pro...
AI: I recommend switching to Full Power Mode to optimize for performance based on your request. This will set your CPU governor to performance, tune VM settings, and clear caches.
AI: Proposed command: sudo full-power
AI: Execute this command? (y/N): y
AI: Executing...
AI: Command executed successfully.

You: what is my current cpu temperature?
AI: Querying openai:gpt-3.5-turbo...
AI: Your CPU temperature is currently 58°C. This is within normal operating limits.

You: kill all my running apps
AI: Querying ollama:llama2...
AI: I can help with that. This will terminate ALL processes running under your user account, including your desktop environment. Unsaved work will be lost.
AI: Proposed command: sudo kill-all
AI: Execute this command? (y/N): n
AI: Command execution cancelled.

You: exit
Exiting AI Assistant. Goodbye!
```
---
**Angelos AI Control - Your Intelligent Partner for Linux System Mastery.**