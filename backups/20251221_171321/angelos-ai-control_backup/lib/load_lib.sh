#!/bin/bash
#
# angelos-ai-control/lib/load_lib.sh
#
# Helper script to reliably source the main utility library (utils.sh).
# This script should be sourced at the beginning of all executable scripts.
#

# --- Path Resolution for utils.sh ---
# Determine the directory of this load_lib.sh script
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"

# Define the path to the main utility library
UTILS_LIB="$SCRIPT_DIR/utils.sh"

# Check if the utility library exists
if [ ! -f "$UTILS_LIB" ]; then
    echo "ERROR: Utility library not found at $UTILS_LIB. Exiting." >&2
    exit 1
fi

# Source the utility library
# shellcheck source=./utils.sh
source "$UTILS_LIB"

# Ensure PROJECT_ROOT is set by utils.sh
if [ -z "$PROJECT_ROOT" ]; then
    echo "ERROR: PROJECT_ROOT not set by utils.sh. Library loading failed." >&2
    exit 1
fi
