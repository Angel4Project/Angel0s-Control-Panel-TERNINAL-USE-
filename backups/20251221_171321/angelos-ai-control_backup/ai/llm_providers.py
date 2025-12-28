# angelos-ai-control/ai/llm_providers.py
#
# Abstraction layer for various Large Language Model (LLM) providers.
# This module defines a common interface and implements concrete classes
# for different LLM services, allowing the AI assistant to be multi-modal.
#
import os
import sys
from abc import ABC, abstractmethod
from typing import Optional, Dict, Any, List
from threading import Thread, Event

# Import local configuration
from .llm_config import llm_config

# --- External LLM Client Imports (conditional, will be handled by installer) ---
try:
    import google.generativeai as genai
    from google.genergenerativeai.types import GenerationConfig
except ImportError:
    genai = None
    GenerationConfig = None
    print("Warning: Google Generative AI client not installed. Gemini models will be unavailable.", file=sys.stderr)

try:
    import openai
except ImportError:
    openai = None
    print("Warning: OpenAI client not installed. GPT models will be unavailable.", file=sys.stderr)

try:
    import anthropic
except ImportError:
    anthropic = None
    print("Warning: Anthropic client not installed. Claude models will be unavailable.", file=sys.stderr)

try:
    import ollama
    # Attempt to ping Ollama server to confirm availability
    _ollama_server_available = False
    _ollama_base_url = llm_config.get_ollama_base_url()
    try:
        if ollama.Client(host=_ollama_base_url).list(): # Attempt to list models as a ping
            _ollama_server_available = True
            # Discover and update Ollama models
            ollama_models_list = [m['name'] for m in ollama.Client(host=_ollama_base_url).list()['models']]
            llm_config.update_ollama_models(ollama_models_list)
            print(f"Info: Ollama server {_ollama_base_url} is available. Models: {', '.join(ollama_models_list)}", file=sys.stderr)
        else:
            print(f"Warning: Ollama server {_ollama_base_url} is unreachable or has no models.", file=sys.stderr)
    except Exception as e:
        print(f"Warning: Could not connect to Ollama server at {_ollama_base_url}: {e}. Ollama models will be unavailable.", file=sys.stderr)
    
except ImportError:
    ollama = None
    _ollama_server_available = False
    print("Warning: Ollama client not installed. Ollama models will be unavailable.", file=sys.stderr)

# Hugging Face: typically uses `transformers` or `inference_client`
try:
    from huggingface_hub import InferenceClient
except ImportError:
    InferenceClient = None
    print("Warning: Hugging Face Inference Client not installed. HF models will be unavailable.", file=sys.stderr)

# NVIDIA NIM - no dedicated client library, uses standard HTTP requests
import requests


# --- Abstract Base Class for LLM Providers ---
class AbstractLLMProvider(ABC):
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        self.model_name = model_name
        self.api_key = api_key
        self.provider_id = self.__class__.__name__.lower().replace('provider', '')

    @abstractmethod
    def generate_content(self, prompt: str, **kwargs) -> Optional[str]:
        """Generates content based on the given prompt."""
        pass

    @abstractmethod
    def is_available(self) -> bool:
        """Checks if the provider's client and API key are available."""
        pass

    def get_model_id(self) -> str:
        """Returns a unique ID for the model (provider_id:model_name)."""
        return f"{self.provider_id}:{self.model_name}"

    def __str__(self):
        return f"{self.provider_id.capitalize()} ({self.model_name})"


# --- Concrete LLM Provider Implementations ---

class GeminiProvider(AbstractLLMProvider):
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        super().__init__(model_name, api_key)
        self.client = None
        if self.is_available():
            try:
                genai.configure(api_key=self.api_key)
                self.client = genai.GenerativeModel(self.model_name)
            except Exception as e:
                print(f"Error initializing Gemini client for {model_name}: {e}", file=sys.stderr)
                self.client = None

    def is_available(self) -> bool:
        return genai is not None and self.api_key is not None and self.api_key != ""

    def generate_content(self, prompt: str, temperature: float = 0.7, max_tokens: int = 1000, **kwargs) -> Optional[str]:
        if not self.is_available() or self.client is None:
            return None
        try:
            config = GenerationConfig(temperature=temperature, max_output_tokens=max_tokens)
            response = self.client.generate_content(prompt, generation_config=config, **kwargs)
            return response.text
        except Exception as e:
            print(f"Error generating content with Gemini ({self.model_name}): {e}", file=sys.stderr)
            return None

class OpenAIProvider(AbstractLLMProvider):
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        super().__init__(model_name, api_key)
        self.client = None
        if self.is_available():
            try:
                self.client = openai.OpenAI(api_key=self.api_key)
            except Exception as e:
                print(f"Error initializing OpenAI client: {e}", file=sys.stderr)
                self.client = None

    def is_available(self) -> bool:
        return openai is not None and self.api_key is not None and self.api_key != "" and self.client is not None

    def generate_content(self, prompt: str, temperature: float = 0.7, max_tokens: int = 1000, **kwargs) -> Optional[str]:
        if not self.is_available():
            return None
        try:
            response = self.client.chat.completions.create(
                model=self.model_name,
                messages=[{"role": "user", "content": prompt}],
                temperature=temperature,
                max_tokens=max_tokens,
                **kwargs
            )
            return response.choices[0].message.content
        except Exception as e:
            print(f"Error generating content with OpenAI ({self.model_name}): {e}", file=sys.stderr)
            return None

class AnthropicProvider(AbstractLLMProvider):
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        super().__init__(model_name, api_key)
        self.client = None
        if self.is_available():
            try:
                self.client = anthropic.Anthropic(api_key=self.api_key)
            except Exception as e:
                print(f"Error initializing Anthropic client: {e}", file=sys.stderr)
                self.client = None

    def is_available(self) -> bool:
        return anthropic is not None and self.api_key is not None and self.api_key != "" and self.client is not None

    def generate_content(self, prompt: str, temperature: float = 0.7, max_tokens: int = 1000, **kwargs) -> Optional[str]:
        if not self.is_available():
            return None
        try:
            response = self.client.messages.create(
                model=self.model_name,
                max_tokens=max_tokens,
                temperature=temperature,
                messages=[
                    {"role": "user", "content": prompt}
                ],
                **kwargs
            )
            return response.content[0].text
        except Exception as e:
            print(f"Error generating content with Anthropic ({self.model_name}): {e}", file=sys.stderr)
            return None

class OllamaProvider(AbstractLLMProvider):
    def __init__(self, model_name: str, base_url: str):
        super().__init__(model_name)
        self.base_url = base_url
        self.client = None
        if self.is_available():
            try:
                self.client = ollama.Client(host=self.base_url)
            except Exception as e:
                print(f"Error initializing Ollama client at {base_url}: {e}", file=sys.stderr)
                self.client = None

    def is_available(self) -> bool:
        # Check if Ollama client is installed and server is reachable
        return ollama is not None and self.client is not None and _ollama_server_available and self.model_name in llm_config.get_ollama_models()

    def generate_content(self, prompt: str, temperature: float = 0.7, **kwargs) -> Optional[str]:
        if not self.is_available():
            return None
        try:
            # Ollama doesn't always support temperature parameter directly in completion
            # max_tokens might be 'num_predict'
            response = self.client.generate(model=self.model_name, prompt=prompt, options={'temperature': temperature})
            return response['response']
        except Exception as e:
            print(f"Error generating content with Ollama ({self.model_name}): {e}", file=sys.stderr)
            return None

class HuggingFaceProvider(AbstractLLMProvider):
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        super().__init__(model_name, api_key)
        self.client = None
        if self.is_available():
            try:
                self.client = InferenceClient(model=model_name, token=api_key)
            except Exception as e:
                print(f"Error initializing Hugging Face InferenceClient for {model_name}: {e}", file=sys.stderr)
                self.client = None

    def is_available(self) -> bool:
        return InferenceClient is not None and self.api_key is not None and self.api_key != "" and self.client is not None

    def generate_content(self, prompt: str, temperature: float = 0.7, max_tokens: int = 1000, **kwargs) -> Optional[str]:
        if not self.is_available():
            return None
        try:
            # HuggingFace Inference API doesn't have a unified 'generate_content'
            # Need to adapt based on model type (text-generation, conversational)
            # For simplicity, using text_generation for now
            response = self.client.text_generation(
                prompt,
                max_new_tokens=max_tokens,
                temperature=temperature,
                **kwargs
            )
            return response
        except Exception as e:
            print(f"Error generating content with Hugging Face ({self.model_name}): {e}", file=sys.stderr)
            return None


class NVIDIAProvider(AbstractLLMProvider):
    # NVIDIA NIM uses standard API client based on OpenAI style or direct requests
    # For simplicity, we'll use requests directly for a basic implementation
    def __init__(self, model_name: str, api_key: Optional[str] = None):
        super().__init__(model_name, api_key)
        # NVIDIA NIM endpoints are usually: https://api.nvcf.nvidia.com/v2/nvcf/pex/v1/functions/<MODEL_ID>/versions/<VERSION_ID>/
        # Or if using an OpenAI-compatible endpoint: https://api.nvcf.nvidia.com/v1/chat/completions
        # We assume a base URL might be needed or specific model IDs
        self.base_url = "https://api.nvcf.nvidia.com/v1/chat/completions" # Common endpoint for NIM chat completions
        self.headers = {
            "Authorization": f"Bearer {self.api_key}",
            "Accept": "application/json",
            "Content-Type": "application/json"
        }
        self.client = requests # Use requests as the client

    def is_available(self) -> bool:
        return self.api_key is not None and self.api_key != ""

    def generate_content(self, prompt: str, temperature: float = 0.7, max_tokens: int = 1000, **kwargs) -> Optional[str]:
        if not self.is_available():
            return None
        try:
            payload = {
                "model": self.model_name,
                "messages": [{"role": "user", "content": prompt}],
                "temperature": temperature,
                "max_tokens": max_tokens,
                "stream": False # For now, no streaming
            }
            response = self.client.post(self.base_url, headers=self.headers, json=payload, **kwargs)
            response.raise_for_status() # Raise an exception for HTTP errors
            return response.json()['choices'][0]['message']['content']
        except Exception as e:
            print(f"Error generating content with NVIDIA NIM ({self.model_name}): {e}", file=sys.stderr)
            return None


# --- Provider Factory ---
def get_llm_provider(model_id: str) -> Optional[AbstractLLMProvider]:
    """
    Returns an initialized LLM provider instance based on a model ID (e.g., "gemini:gemini-pro").
    """
    parts = model_id.split(':', 1)
    if len(parts) != 2:
        print(f"Error: Invalid model ID format: {model_id}. Expected 'provider:model_name'.", file=sys.stderr)
        return None

    provider_type, model_name = parts

    if provider_type == 'gemini':
        api_key = llm_config.get_api_key('gemini')
        if api_key: return GeminiProvider(model_name, api_key)
    elif provider_type == 'openai':
        api_key = llm_config.get_api_key('openai')
        if api_key: return OpenAIProvider(model_name, api_key)
    elif provider_type == 'anthropic':
        api_key = llm_config.get_api_key('anthropic')
        if api_key: return AnthropicProvider(model_name, api_key)
    elif provider_type == 'ollama':
        base_url = llm_config.get_ollama_base_url()
        if ollama is not None and _ollama_server_available: # Ensure Ollama server is checked during init
            return OllamaProvider(model_name, base_url)
    elif provider_type == 'hf': # Hugging Face
        api_key = llm_config.get('HF_API_TOKEN')
        if api_key: return HuggingFaceProvider(model_name, api_key)
    elif provider_type == 'nvidia':
        api_key = llm_config.get_api_key('nvidia')
        if api_key: return NVIDIAProvider(model_name, api_key)
    # Add other providers here (OpenRouter, Perplexity etc.) following the pattern
    # OpenRouter and Perplexity typically use OpenAI client compatible APIs.
    # We could implement a generic OpenAI-compatible provider if needed.
    # Grok is not directly accessible via a public API that can be used like this.

    print(f"Warning: Provider '{provider_type}' for model '{model_name}' is not configured or available.", file=sys.stderr)
    return None

def load_active_providers() -> List[AbstractLLMProvider]:
    """
    Loads and returns a list of available LLM providers based on the configured priority.
    """
    active_providers: List[AbstractLLMProvider] = []
    
    # First, try to discover Ollama models dynamically if server is up
    if ollama is not None and _ollama_server_available:
        try:
            ollama_models = [m['name'] for m in ollama.Client(host=llm_config.get_ollama_base_url()).list()['models']]
            llm_config.update_ollama_models(ollama_models)
        except Exception:
            pass # Ignore if listing fails

    for model_id in llm_config.get_model_priority():
        provider = get_llm_provider(model_id)
        if provider and provider.is_available():
            active_providers.append(provider)
        else:
            print(f"Info: Model '{model_id}' is not available (client missing, API key invalid, or server unreachable).", file=sys.stderr)
    
    # Handle the "no API key" or "no provider" scenario
    if not active_providers:
        print("CRITICAL: No active LLM providers configured or available. AI assistant will be severely limited.", file=sys.stderr)
    
    return active_providers
