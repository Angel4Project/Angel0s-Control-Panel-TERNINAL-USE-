# angelos-ai-control/ai/llm_config.py
#
# Centralized configuration management for various LLM providers and API keys.
#
import os
import json
from typing import Optional, Dict, List, Any

class LLMConfig:
    _instance = None
    _config_file_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "config", "llm_api_keys.json")
    _config_data: Dict[str, Any] = {}

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(LLMConfig, cls).__new__(cls)
            cls._instance._load_config()
        return cls._instance

    def _load_config(self):
        """Loads API keys and preferences from a JSON file and environment variables."""
        if os.path.exists(self._config_file_path):
            try:
                with open(self._config_file_path, 'r') as f:
                    self._config_data = json.load(f)
            except json.JSONDecodeError:
                print(f"Warning: Could not parse {self._config_file_path}. Using empty config.", file=sys.stderr)
                self._config_data = {}
        else:
            print(f"Info: {self._config_file_path} not found. Using environment variables and defaults.", file=sys.stderr)
            self._config_data = {}

        # Override with environment variables for security and precedence
        self._config_data['GEMINI_API_KEY'] = os.getenv('GEMINI_API_KEY', self._config_data.get('GEMINI_API_KEY'))
        self._config_data['OPENAI_API_KEY'] = os.getenv('OPENAI_API_KEY', self._config_data.get('OPENAI_API_KEY'))
        self._config_data['ANTHROPIC_API_KEY'] = os.getenv('ANTHROPIC_API_KEY', self._config_data.get('ANTHROPIC_API_KEY'))
        self._config_data['HF_API_TOKEN'] = os.getenv('HF_API_TOKEN', self._config_data.get('HF_API_TOKEN'))
        self._config_data['NVIDIA_API_KEY'] = os.getenv('NVIDIA_API_KEY', self._config_data.get('NVIDIA_API_KEY'))
        self._config_data['PERPLEXITY_API_KEY'] = os.getenv('PERPLEXITY_API_KEY', self._config_data.get('PERPLEXITY_API_KEY'))
        self._config_data['OPENROUTER_API_KEY'] = os.getenv('OPENROUTER_API_KEY', self._config_data.get('OPENROUTER_API_KEY'))
        
        # Ollama specific settings
        self._config_data['OLLAMA_BASE_URL'] = os.getenv('OLLAMA_BASE_URL', self._config_data.get('OLLAMA_BASE_URL', 'http://localhost:11434'))
        self._config_data['OLLAMA_DEFAULT_MODEL'] = os.getenv('OLLAMA_DEFAULT_MODEL', self._config_data.get('OLLAMA_DEFAULT_MODEL', 'llama2'))

        # Grok - typically not directly API, but through another provider like OpenRouter or specific setups.
        # Mistral - often via OpenRouter, Hugging Face Inference API, or their own API.

        # Default model preferences (can be overridden by user in llm_api_keys.json)
        if 'model_priority' not in self._config_data:
            self._config_data['model_priority'] = [
                'gemini-pro',
                'openai:gpt-3.5-turbo',
                'anthropic:claude-3-haiku-20240307',
                'ollama:llama2',
                'hf:mistralai/Mistral-7B-Instruct-v0.2',
                'nvidia:mixtral_8x7b_instruct'
            ]
        
        if 'ollama_models' not in self._config_data:
            self._config_data['ollama_models'] = [] # To be discovered or manually added

    def get_api_key(self, provider_name: str) -> Optional[str]:
        return self._config_data.get(f"{provider_name.upper()}_API_KEY")

    def get_ollama_base_url(self) -> str:
        return self._config_data.get('OLLAMA_BASE_URL', 'http://localhost:11434')

    def get_ollama_default_model(self) -> str:
        return self._config_data.get('OLLAMA_DEFAULT_MODEL', 'llama2')

    def get_ollama_models(self) -> List[str]:
        return self._config_data.get('ollama_models', [])

    def get_model_priority(self) -> List[str]:
        return self._config_data.get('model_priority', [])

    def get(self, key: str, default: Any = None) -> Any:
        return self._config_data.get(key, default)

    def update_ollama_models(self, models: List[str]):
        """Updates the list of available Ollama models."""
        self._config_data['ollama_models'] = list(set(self._config_data.get('ollama_models', []) + models))
        self._save_config()

    def _save_config(self):
        """Saves the current configuration to the JSON file."""
        try:
            with open(self._config_file_path, 'w') as f:
                json.dump(self._config_data, f, indent=2)
        except Exception as e:
            print(f"Error saving LLM configuration to {self._config_file_path}: {e}", file=sys.stderr)

llm_config = LLMConfig() # Instantiate a singleton config object
