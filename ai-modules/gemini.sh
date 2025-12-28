#!/bin/bash
# Gemini AI Integration Module

GEMINI_API_KEY=""
GEMINI_BASE_URL="https://generativelanguage.googleapis.com/v1beta"

# Load API key from secure location
load_gemini_key() {
    local key_file="$ANGELOS_CONFIG/api_keys.json"
    
    if [[ -f "$key_file" ]]; then
        GEMINI_API_KEY=$(jq -r '.gemini // empty' "$key_file" 2>/dev/null)
    fi
    
    # Allow override from environment variable
    if [[ -z "$GEMINI_API_KEY" && -n "${GEMINI_API_KEY_ENV}" ]]; then
        GEMINI_API_KEY="${GEMINI_API_KEY_ENV}"
    fi
    
    if [[ -z "$GEMINI_API_KEY" ]]; then
        log "WARNING" "Gemini API key not found. Set in $key_file or as GEMINI_API_KEY_ENV"
        return 1
    fi
    
    return 0
}

# Query Gemini AI
query_gemini() {
    local prompt="$1"
    local model="${2:-$AI_MODEL}" # Use model from config or argument
    
    if ! load_gemini_key; then
        echo "AI Service Unavailable: No API key for Gemini."
        return 1
    fi
    
    # Properly escape the prompt for JSON
    local escaped_prompt
    escaped_prompt=$(echo "$prompt" | jq -R -s '.' | sed 's/^"//;s/"$//')

    local response
    response=$(curl -s -X POST \
        "${GEMINI_BASE_URL}/models/${model}:generateContent?key=${GEMINI_API_KEY}" \
        -H "Content-Type: application/json" \
        -d "{
            \"contents\": [{
                \"parts\": [{
                    \"text\": \"${escaped_prompt}\"
                }]
            }],
            \"generationConfig\": {
                \"temperature\": ${AI_TEMPERATURE},
                \"maxOutputTokens\": ${AI_MAX_TOKENS}
            }
        }" 2>/dev/null)
    
    if [[ $? -ne 0 ]]; then
        log "ERROR" "Gemini query failed due to network error."
        echo "AI Service Error: Network failure"
        return 1
    fi
    
    # Extract text from response safely
    local ai_text
    ai_text=$(echo "$response" | jq -r '.candidates[0].content.parts[0].text // .error.message // "AI_ERROR"')
    
    if [[ "$ai_text" == "AI_ERROR" ]]; then
        log "ERROR" "Gemini API returned an error: $response"
        echo "AI Service Error: Invalid response from API."
        return 1
    fi
    
    echo "$ai_text"
}

# System optimization advice from AI
get_optimization_advice() {
    local system_info="CPU Temp: $(get_cpu_temp)°C, CPU Load: $(get_cpu_load)%, Power: $(get_power_source), RAM Usage: $(free -m | grep Mem | awk '{printf "%.0f%%", $3/$2*100}')"
    local prompt="As a senior Linux performance engineer, analyze this system data: ${system_info}. Provide 3 specific, actionable optimization recommendations for a developer on Pop!_OS. Be concise and technical. Use markdown."
    
    query_gemini "$prompt"
}

# Troubleshooting assistant
ai_troubleshoot() {
    local issue="$1"
    local system_context="OS: $(lsb_release -ds 2>/dev/null), Kernel: $(uname -r), RAM: $(free -h | grep Mem | awk '{print $2}')"
    local prompt="Act as a Linux troubleshooting expert. A user is experiencing the following issue: '${issue}'. The system context is: ${system_context}. Provide a step-by-step solution. Prioritize safe, non-destructive commands. Use markdown for formatting."
    
    query_gemini "$prompt"
}

# Make functions available to be sourced
export -f load_gemini_key
export -f query_gemini
export -f get_optimization_advice
export -f ai_troubleshoot
