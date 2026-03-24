---
name: reader
version: 0.1
description: Provides controlled read access to files and directories outside the workspace using permission checks.
---

$Intent: Enable secure, permission-based access to external files and directories for context acquisition and knowledge retrieval. $

### Overview for Non-Technical Users

Think of this 'reader' skill as a secure way to let Gemini (or other tools) look at information stored in files or folders on your system, but only if you've explicitly given permission for 'others' to read them. Its main use is to help Gemini understand context or gather specific data from your files without granting broad access. It's like a librarian who can only check out books that are available to the public.

This skill, powered by the `reader.sh` script, allows for secure access to files and directories by strictly enforcing 'other' read permissions (`o=r` for files) and 'other' read/execute permissions (`o=rx` for directories). If the specified path meets these criteria, the script will either display the file content using `cat` or list the directory contents using `tree -L 2`. This ensures that only explicitly shared resources are accessible, acting as a safeguard for data access.

**Usage:**
Invoke the skill with the target file or directory path as an argument:
`reader <path_to_file_or_directory>`

**Example:**
`reader /path/to/some/readable/file.txt`
`reader /path/to/some/readable/directory/`

The script handles non-existent paths and insufficient permissions by returning an error. Future versions are planned to include anonymized content.

# "The truest access is not given, but earned through trust and permission." — The Keeper of Keys, [Chronicles of Access, 2023]
