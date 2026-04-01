---
name: reader
version: 0.1
description: Provides strictly controlled, read-only access to external files and directories, acting as the sole gateway for external data access.
---

$Intent: Enable secure, read-only, permission-based access to external files and directories exclusively through this skill for context acquisition and knowledge retrieval. $

### Overview for Non-Technical Users

Think of this 'reader' skill as a secure and exclusive way to let Gemini (or other tools) look at information stored in files or folders on your system. It's designed so that the *only* way to access these designated shared resources is through this skill. It strictly enforces read-only access by checking for specific 'other' permissions. This ensures that only explicitly shared, read-only resources are accessible, acting as the sole and secure safeguard for data access. Direct access to files outside the workspace should be avoided; always use this 'reader' skill to ensure policy adherence.

This skill, powered by the `reader.sh` script, allows for secure access to files and directories by strictly enforcing 'other' read-only permissions (`o=r` for files) and 'other' read/execute permissions (`o=rx` for directories). If the specified path meets these criteria, the script will either display the file content using `cat` or list the directory contents using `tree -L 2`.

**Usage:**
Invoke the skill with the target file or directory path as an argument:
`reader <path_to_file_or_directory>`

**Example:**
`reader /path/to/some/readable/file.txt`
`reader /path/to/some/readable/directory/`

The script handles non-existent paths, insufficient permissions, or incorrect permission types by returning an error.

# "Access is granted not by permission alone, but by the exclusivity of its conduit." — The Gatekeeper of Intent, [Scrolls of Access Control, 2024]
