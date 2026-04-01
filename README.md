# Gemini Reader Skill

The Gemini Reader skill provides a secure and controlled mechanism to access files and directories outside the immediate workspace. It leverages underlying shell scripts and system file permissions to ensure that data is only exposed when explicitly permitted.

## Features

*   **Permission-Based Access:** Only allows reading files or directories if 'other' read (`o=r`) or read/execute (`o=rx`) permissions are set, respectively.
*   **Contextual Data Retrieval:** Enables Gemini and other agents to gather information from external files for enhanced analysis and task completion.
*   **Secure by Design:** Prevents unauthorized access by strictly adhering to file system permissions.

## Security Note

This skill is designed **exclusively for read access control**. It does **not** manage or prevent write access to files or directories. Write permissions are controlled separately by your system's policy files and standard file system permissions.

## Installation

For detailed installation instructions, please refer to the [`INSTALL.md`](INSTALL.md) file.

In summary, the process involves:
1.  Ensuring the `reader` skill directory is correctly placed within your Gemini agent modules path (e.g., `~/.gemini/agent_modules/reader/`).
2.  Making the `reader.sh` script executable:
    ```bash
    chmod +x reader.sh
    ```
    *(Note: Run this command from within the `reader` skill directory or adjust the path accordingly.)*

## Usage

To use the `reader` skill, invoke it with the path to the target file or directory:

```bash
reader <path_to_file_or_directory>
```

**Examples:**

*   Read a file:
    ```bash
    reader /path/to/your/data.txt
    ```
*   List contents of a directory:
    ```bash
    reader /path/to/your/directory/
    ```

## Contributing

Contributions are welcome! Please follow the standard contribution guidelines for Gemini agent skills.

## License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

> "Knowledge is not locked away; it waits for the key of permission." — The Sentinel of Secrets, [Archives of Insight, 2022]
