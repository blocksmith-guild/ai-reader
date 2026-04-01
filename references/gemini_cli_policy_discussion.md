I am unable to directly investigate the Gemini CLI's policy files in `~/.gemini/policies/*.toml` or access its policy configuration documentation, as the tools I used for investigation timed out.

However, I can explain the general concept of how such a policy would likely work to achieve your goal:

The objective is to ensure that any request to read files outside the current workspace is routed exclusively through the `reader` skill, and any other method (like direct calls to Gemini's internal `read_file` tool or arbitrary shell commands) is blocked.

A policy defined in `.toml` files within `~/.gemini/policies/` would typically specify rules that govern the execution of tools and skills. To enforce your requirement, such a policy would likely need to:

1.  **Define an operation:** A rule targeting operations related to reading external files or resources.
2.  **Specify conditions:** These conditions would identify when this policy should apply (e.g., when a file outside the workspace is requested).
3.  **Enforce allowed actions:** The policy would then dictate that *only* the `reader` skill is permitted to perform this operation.
4.  **Deny other actions:** Explicitly deny direct use of other tools or commands that could bypass the `reader` skill for external file access.

**Hypothetical Structure (Conceptual Example):**

Gemini CLI's policy files often use TOML format. A rule might conceptually look like this:

```toml
[[policy]]
description = "Enforce exclusive use of 'reader' skill for external file access."
condition = { operation = "read_external_resource" } # Or a more specific condition like "tool_invocation" with arguments
enforcement = { method = "allow_only", target = "skill.reader" }
deny_message = "Access to external files must be handled exclusively by the 'reader' skill."

[[policy]]
description = "Block direct 'read_file' tool usage for external resources."
condition = { tool = "read_file", resource_scope = "external" }
enforcement = { method = "deny" }
deny_message = "Direct file reading is disallowed; use the 'reader' skill instead."
```
**Please note:** The above is a **hypothetical example** illustrating the *concept*. The actual syntax, keywords (`operation`, `enforcement`, `method`, `target`, `tool`, `resource_scope`), and capabilities would depend on Gemini CLI's specific policy definition language.

**To proceed, we would need to:**

*   **Consult Gemini CLI's documentation:** Look for information on how to define access control policies, particularly regarding tool/skill invocation and resource access.
*   **Examine existing policy files:** If there are any `.toml` files in `~/.gemini/policies/`, examining their structure and syntax could provide clues.

Do you have access to any Gemini CLI documentation regarding policy configuration, or are there existing `.toml` files in `~/.gemini/policies/` that we could examine for examples?
