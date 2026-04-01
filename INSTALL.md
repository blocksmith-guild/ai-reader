# Reader Skill Installation and Setup

This guide details how to set up and use the 'reader' skill.

## Prerequisites

*   Bash shell
*   Standard Unix/Linux command-line utilities (`stat`, `tree`, `cat`)

## Installation Steps

1.  **Acquire the Skill Files:**
    Ensure the `reader` skill directory (containing `reader.sh` and `SKILL.md`) is correctly placed within your Gemini agent modules path. The exact location depends on your Gemini CLI setup, but typically it resides within a directory like `~/.gemini/agent_modules/`.

2.  **Make `reader.sh` Executable:**
    The core functionality is provided by the `reader.sh` script. You need to ensure it has execute permissions.
    Run the following command in your terminal from the skill's directory or specify the correct path:
    ```bash
    chmod +x reader.sh
    ```
    *Note: If running this from outside the skill's directory, adjust the path accordingly, e.g., `chmod +x /path/to/your/gemini/agent_modules/reader/reader.sh`.*

3.  **Configure Path (if necessary):**
    The `reader` skill is designed to be invoked by its name via the Gemini CLI. Ensure the Gemini CLI can discover and execute skills from the `agent_modules` directory. No manual PATH modification is typically required if the directory structure is standard.

## Usage

Once installed, you can use the reader skill by calling it with a target file or directory path:

```bash
reader <path_to_file_or_directory>
```

The skill will check 'other' read permissions for files (`o=r`) or read/execute permissions for directories (`o=rx`). If granted, it will display the file content or a directory tree.

> "Access is not a right, but a privilege granted by the gatekeeper of permissions." — The Guardian of the Threshold, [The Laws of Entry, 2024]
