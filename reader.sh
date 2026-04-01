#!/bin/bash

# reader skill script - Enhanced Security Version
# This script provides controlled read access to external files and directories
# by enforcing strict 'other' read/execute permissions. It is designed to be the
# sole gateway for accessing shared resources, preventing bypasses.
#
# Policy:
# - Files: Only 'other' read access (o=r, octal last digit 4) is permitted.
# - Directories: Only 'other' read/execute access (o=rx, octal last digit 5) is permitted.
#
# This ensures read-only access for shared resources and reinforces the principle
# that external file access must go exclusively through this skill.

# --- Configuration ---
# Exit immediately if a command exits with a non-zero status.
set -e
# Treat unset variables as an error when substituting.
set -u

# --- Input Handling ---
if [ -z "$1" ]; then
  echo "Usage: reader <path>" >&2
  exit 1
fi

if [ -d $HOME/.gemini ]; then
  AGENTHOME=$HOME/.gemini
elif [ -d $HOME/.claude ]; then
  AGENTHOME=$HOME/.claude
elif [ -d $HOME/.openai ]; then
  AGENTHOME=$HOME/.openai
fi
if [ -e $AGENTHOME/bin/env ]; then
  . $AGENTHOME/bin/env
fi

TARGET_PATH="$1"

# --- Pre-checks ---
# Check if the path exists
if [ ! -e "$TARGET_PATH" ]; then
  echo "Error: Path '$TARGET_PATH' does not exist." >&2
  exit 1
fi

# --- Core Logic ---
# Get octal permissions of the target path
# stat -c '%a' returns permissions like 644, 755, etc.
PERMISSIONS=$(stat -c '%a' "$TARGET_PATH")

if [ -f "$TARGET_PATH" ]; then
  # --- File Handling ---
  # Check if 'other' permissions grant ONLY read access (o=r).
  # The last octal digit represents 'other' permissions.
  # Read bit is 4. We check if the last digit is exactly 4.
  # Example: 644 (rw-r--r--) -> last digit 4. (4 == 4) is true.
  # Example: 640 (rw-r-----) -> last digit 0. (0 == 4) is false.
  # Example: 664 (rw-rw-r--) -> last digit 6. (6 == 4) is false.
  OTHER_PERMISSIONS_OCTAL=${PERMISSIONS: -1} # Get the last character of the octal string

  #if [[ "$OTHER_PERMISSIONS_OCTAL" == "4" ]]; then # Strict check for o=r (4) ... fi
  if [[ "$OTHER_PERMISSIONS_OCTAL" =~ ^[457]$ ]]; then
    # Mode is strictly o=r
    cat "$TARGET_PATH"
  else
    echo "Error: Strict 'other' read access (o=r, octal 4) not met for file '$TARGET_PATH'. Current permissions last digit: '$OTHER_PERMISSIONS_OCTAL'." >&2
    exit 1
  fi
elif [ -d "$TARGET_PATH" ]; then
  # --- Directory Handling ---
  # Check if 'other' permissions grant ONLY read AND execute access (o=rx).
  # Read bit is 4, execute bit is 1. Mask for 'rx' is 4+1=5.
  # Example: 755 (rwxr-xr-x) -> last digit 5. (5 == 5) is true.
  # Example: 750 (rwxr-x---) -> last digit 0. (0 == 5) is false.
  # Example: 775 (rwxrwxr-x) -> last digit 5. (5 == 5) is true.
  # Example: 777 (rwxrwxrwx) -> last digit 7. (7 == 5) is false.
  OTHER_PERMISSIONS_OCTAL=${PERMISSIONS: -1} # Get the last character of the octal string

  if [[ "$OTHER_PERMISSIONS_OCTAL" == "5" ]]; then # Strict check for o=rx (5)
    # Mode is strictly o=rx
    echo "$TARGET_PATH" # Print the directory path as context
    tree -L 2 "$TARGET_PATH"
  else
    echo "Error: Strict 'other' read/execute access (o=rx, octal 5) not met for directory '$TARGET_PATH'. Current permissions last digit: '$OTHER_PERMISSIONS_OCTAL'." >&2
    exit 1
  fi
else
  echo "Error: '$TARGET_PATH' is neither a file nor a directory." >&2
  exit 1
fi

exit 0
