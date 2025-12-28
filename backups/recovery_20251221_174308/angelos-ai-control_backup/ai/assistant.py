#!/usr/bin/env python3
#
# angelos-ai-control/ai/assistant.py
#
# Angelos AI Command-Line Assistant: Interacts with multiple LLM providers
# to analyze system state and execute actions based on natural language input.
#
import os
import json
import subprocess
import sys
import argparse
from typing import Optional, Dict, List, Any

# Import local configuration and LLM provider abstraction
from .llm_config import llm_config
from .llm_providers import load_active_providers, AbstractLLMProvider

# --- Configuration & Setup ---
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONFIG_DIR = os.path.join(PROJECT_ROOT, "config")
MACHINE_CONF = os.path.join(CONFIG_DIR, "machine.json")
PROFILES_CONF = os.path.join(CONFIG_DIR, "power_profiles.json")
AUTO_MODE_CONF = os.path.join(CONFIG_DIR, "auto_mode.conf")

# Load machine-specific configuration
machine_config: Dict[str, Any] = {}
if os.path.exists(MACHINE_CONF):
    try:
        with open(MACHINE_CONF, 'r') as f:
            machine_config = json.load(f)
    except json.JSONDecodeError:
        print(f"Warning: Could not parse {MACHINE_CONF}. Using empty machine config.", file=sys.stderr)

# --- Helper Functions ---

def run_shell_command(command: str, check_output: bool = True, timeout: Optional[int] = 30) -> Optional[str]:
    """Executes a shell command and returns its output or status."""
    try:
        if check_output:
            result = subprocess.run(
                command, shell=True, check=True, text=True, capture_output=True, timeout=timeout
            )
            return result.stdout.strip()
        else:
            subprocess.run(
                command, shell=True, check=True, timeout=timeout
            )
            return "Command executed successfully."
    except subprocess.CalledProcessError as e:
        print(f"Command failed: {e.cmd}", file=sys.stderr)
        print(f"Stdout: {e.stdout}", file=sys.stderr)
        print(f"Stderr: {e.stderr}", file=sys.stderr)
        return None
    except subprocess.TimeoutExpired:
        print(f"Command timed out after {timeout} seconds: {command}", file=sys.stderr)
        return None
    except Exception as e:
        print(f"An unexpected error occurred: {e}", file=sys.stderr)
        return None

def get_system_state() -> Dict[str, Any]:
    """Gathers current system state to provide context to the AI."""
    state = {
        "current_mode": "unknown",
        "power_source": "unknown",
        "cpu_load_percent": 0,
        "cpu_temp_celsius": 0,
        "ram_usage_mb": 0,
        "disk_io_kbps": {"read": 0, "write": 0},
        "has_battery": machine_config.get("system_info", {}).get("has_battery", False),
        "detected_tools": machine_config.get("tool_availability", {}),
        "os_info": machine_config.get("system_info", {}).get("os_id", "Unknown")
    }

    # Get current mode (from state file if available)
    state_file = "/tmp/angelos_ai_control_current_mode.state"
    if os.path.exists(state_file):
        with open(state_file, 'r') as f:
            state["current_mode"] = f.read().strip()

    # Get power source
    if state["has_battery"] and state["detected_tools"].get("has_acpi"):
        acpi_output = run_shell_command("acpi -a", check_output=True)
        if acpi_output:
            state["power_source"] = acpi_output.split(':')[1].strip().split(' ')[0]

    # Get CPU load (using /proc/loadavg for quick check)
    loadavg_output = run_shell_command("cat /proc/loadavg", check_output=True)
    if loadavg_output:
        try:
            # 1-minute load average
            state["cpu_load_percent"] = float(loadavg_output.split(' ')[0])
            # For a more accurate percentage, one would need to calculate over time.
            # This is a basic load average, not a % usage.
        except ValueError:
            pass

    # Get CPU temperature
    if state["detected_tools"].get("has_sensors"):
        temp = run_shell_command("sensors | grep 'Package id' | awk '{print $4}' | sed 's/+//;s/°C//'", check_output=True)
        if temp and temp.replace('.', '', 1).isdigit():
            state["cpu_temp_celsius"] = int(float(temp))
    elif machine_config.get("performance_tuning", {}).get("thermal_zone_path"):
        thermal_path = machine_config["performance_tuning"]["thermal_zone_path"]
        if os.path.exists(thermal_path):
            temp = run_shell_command(f"cat {thermal_path}", check_output=True)
            if temp and temp.isdigit():
                state["cpu_temp_celsius"] = int(temp) / 1000

    # Get RAM usage (in MB)
    mem_output = run_shell_command("free -m | grep Mem", check_output=True)
    if mem_output:
        try:
            total_mem = int(mem_output.split()[1])
            free_mem = int(mem_output.split()[3])
            state["ram_usage_mb"] = total_mem - free_mem # Used RAM
        except (ValueError, IndexError):
            pass

    # Disk I/O (simplistic for now)
    # Could parse /proc/diskstats for more detail
    # For now, just a placeholder. Advanced would use iostat.
    # Placeholder: state["disk_io_kbps"] = {"read": X, "write": Y}


    return state

def generate_ai_response(user_query: str, system_state: Dict[str, Any], active_providers: List[AbstractLLMProvider]) -> Dict[str, Any]:
    """Constructs a prompt for the selected LLM and gets a structured response."""
    if not active_providers:
        return {"error": "No active LLM providers configured or available. Cannot process query."}

    # Define AI's persona and capabilities
    persona = (
        "You are an expert Linux Systems Architect and Performance Optimization AI named Angelos. "
        "Your goal is to assist the user in managing their Linux system, specifically a MacBook Air 2017 running Pop!_OS. "
        "You have access to powerful system control scripts. "
        "You must respond in a structured JSON format to propose actions or provide information."
        "Always prioritize system stability and safety. When suggesting commands, use the exact available actions."
    )

    # Define available actions (mapping to bin scripts)
    # These map to the actual bin scripts.
    available_actions = {
        "full-power": {"description": "Activates high-performance mode.", "usage": "sudo full-power"},
        "normal-mode": {"description": "Restores balanced mode.", "usage": "sudo normal-mode"},
        "power-save": {"description": "Activates power-saving mode.", "usage": "sudo power-save"},
        "smart-auto": {"description": "Triggers a one-time smart auto-mode evaluation.", "usage": "sudo smart-auto"},
        "hard-reset": {"description": "Reboots the system (requires confirmation).", "usage": "sudo hard-reset"},
        "safe-shutdown": {"description": "Shuts down the system (requires confirmation).", "usage": "sudo safe-shutdown"},
        "kill-all": {"description": "Kills all user processes (requires confirmation).", "usage": "sudo kill-all"},
    }

    # Construct the full prompt
    prompt = f"""{persona}

Current System State (JSON):
```json
{json.dumps(system_state, indent=2)}
```

Available System Actions (JSON - use only 'command' key for direct execution, 'description' for explanation):
```json
{json.dumps(available_actions, indent=2)}
```

User Query: "{user_query}"

Based on the user's query and the current system state, propose a single, most relevant action or provide requested information.
If proposing an action, respond with a JSON object containing an 'action' key. This 'action' object MUST contain 'command' and 'explanation' keys. The 'command' value should be the full shell command to execute (e.g., "sudo full-power"). The 'explanation' should be a user-friendly description of what the command does.
If providing information, respond with a JSON object containing an 'information' key, with the value being the requested text.
If you cannot fulfill the request or if it's too ambiguous, respond with an 'error' key.

Example Action Response:
```json
{{
  "action": {{
    "command": "sudo full-power",
    "explanation": "I recommend switching to Full Power Mode to optimize for performance based on your request. This will set your CPU governor to performance, tune VM settings, and clear caches."
  }}
}}
```

Example Information Response:
```json
{{
  "information": "Your CPU temperature is currently {system_state['cpu_temp_celsius']}°C. This is within normal operating limits."
}}
```

Example Error Response:
```json
{{
  "error": "I'm sorry, I don't understand your request or cannot fulfill it safely."
}}
```
"""
    
    # Try active providers in order of priority
    for provider in active_providers:
        try:
            print(f"AI: Querying {provider}...", file=sys.stderr)
            response_text = provider.generate_content(prompt)
            if response_text:
                # Attempt to parse the response as JSON
                if response_text.startswith("```json") and response_text.endswith("```"):
                    response_text = response_text[7:-3].strip()
                
                # Basic validation that it's a JSON object
                parsed_response = json.loads(response_text)
                if isinstance(parsed_response, dict) and any(k in parsed_response for k in ["action", "information", "error"]):
                    return parsed_response
                else:
                    print(f"Warning: Provider {provider} returned invalid JSON format. Trying next provider.", file=sys.stderr)
        except Exception as e:
            print(f"Error with provider {provider}: {e}. Trying next provider.", file=sys.stderr)
    
    return {"error": "All active LLM providers failed to generate a valid response."}

def main():
    parser = argparse.ArgumentParser(description="Angelos AI Command-Line Assistant")
    parser.add_argument("--query", type=str, help="Direct query to the AI assistant.")
    args = parser.parse_args()

    print(f"{os.linesep}{'-'*50}")
    print("🤖 Angelos AI Assistant (Type 'exit' to quit)")
    print("   Type 'help' for available commands.")
    print(f"{'-'*50}{os.linesep}")

    active_providers = load_active_providers()
    if not active_providers:
        print("WARNING: No LLM providers are available. AI assistant functionality will be severely limited or unavailable.", file=sys.stderr)
        print("Please check your API keys and Ollama server status.", file=sys.stderr)

    while True:
        try:
            if args.query:
                user_input = args.query
                print(f"You: {user_input}")
                args.query = None # Only process direct query once
            else:
                user_input = input("You: ").strip()

            if user_input.lower() == 'exit':
                print("Exiting AI Assistant. Goodbye!")
                break
            elif user_input.lower() == 'help':
                print("""
AI Assistant Help:
  - Ask questions about your system: \"What is my CPU temp?\", \"Am I on battery?\"
  - Request actions: \"Set to full power\", \"Reboot my system\"
  - Available commands:
    full-power, normal-mode, power-save, smart-auto, hard-reset, safe-shutdown, kill-all
  - Type 'exit' to quit.
                """)
                continue
            
            if not user_input:
                continue

            print("AI: Thinking...", end='\r', flush=True)

            system_state = get_system_state()
            ai_response = generate_ai_response(user_input, system_state, active_providers)
            
            # Clear "Thinking..." message
            sys.stdout.write('\x1b[2K\r') # ANSI escape code to clear line and move cursor to start

            if "action" in ai_response:
                command = ai_response["action"]["command"]
                explanation = ai_response["action"]["explanation"]
                
                print(f"AI: {explanation}")
                print(f"AI: Proposed command: {command}")
                
                confirm = input("AI: Execute this command? (y/N): ").strip().lower()
                if confirm == 'y':
                    print("AI: Executing...")
                    # Note: run_shell_command might print to stderr itself
                    result = run_shell_command(command, check_output=False) # Let sudo handle output
                    if result:
                        print("AI: Command executed successfully.")
                    else:
                        print("AI: Command execution failed. Check terminal output for details.")
                else:
                    print("AI: Command execution cancelled.")
            elif "information" in ai_response:
                print(f"AI: {ai_response['information']}")
            elif "error" in ai_response:
                print(f"AI: {ai_response['error']}")
            else:
                print("AI: Received an unrecognized response format from the active LLM. Please try again.")
            
        except KeyboardInterrupt:
            print("\nExiting AI Assistant. Goodbye!")
            break
        except Exception as e:
            print(f"An unexpected error occurred in the assistant: {e}", file=sys.stderr)
            print("Please report this issue.", file=sys.stderr)

if __name__ == "__main__":
    main()