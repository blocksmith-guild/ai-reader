#!/bin/bash

# reader skill script
# This script checks file/directory access based on 'other' permissions.
# If it's a file and 'other' has read access (o=r), it cats the file.
# If it's a directory and 'other' has read and execute access (o=rx), it runs 'tree -L 2'.
# Otherwise, it outputs an error.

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
  # Check if 'other' permissions grant read access.
  # The last octal digit represents 'other' permissions.
  # Read bit is 4. We check if the last digit has the 4-bit set.
  # Example: 644 (rw-r--r--) -> last digit 4. (4 & 4) == 4. So o=r is true.
  # Example: 600 (rw-------) -> last digit 0. (0 & 4) == 0. So o=r is false.
  OTHER_PERMISSIONS_OCTAL=${PERMISSIONS: -1} # Get the last character of the octal string

  if [[ "$OTHER_PERMISSIONS_OCTAL" =~ [46] ]]; then # Checks if the last digit is 4 or 6, indicating read permission for others
    # Mode is o=r (or o=rw, o=rwx if last digit is 6 or 7)
    cat "$TARGET_PATH"
  else
    echo "Error: No 'other' read access for file '$TARGET_PATH'." >&2
    exit 1
  fi
elif [ -d "$TARGET_PATH" ]; then
  # --- Directory Handling ---
  # Check if 'other' permissions grant read AND execute access (o=rx).
  # Read bit is 4, execute bit is 1. We check if the last digit has both bits set.
  # The mask for 'rx' for others is 4 (read) + 1 (execute) = 5.
  # Example: 755 (rwxr-xr-x) -> last digit 5. (5 & 5) == 5. So o=rx is true.
  # Example: 750 (rwxr-x---) -> last digit 0. (0 & 5) == 0. So o=rx is false.
  OTHER_PERMISSIONS_OCTAL=${PERMISSIONS: -1} # Get the last character of the octal string

  if [[ "$OTHER_PERMISSIONS_OCTAL" =~ [57] ]]; then # Checks if the last digit is 5 or 7, indicating read and execute for others
    echo "$TARGET_PATH"
    tree -L 2 "$TARGET_PATH"
  else
    echo "Error: No 'other' read/execute access for directory '$TARGET_PATH'." >&2
    exit 1
  fi
else
  echo "Error: '$TARGET_PATH' is neither a file nor a directory." >&2
  exit 1
fi

exit 0
