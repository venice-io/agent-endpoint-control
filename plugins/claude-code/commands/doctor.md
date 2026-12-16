---
description: Check Venice Agent Endpoint Control setup (Venice address, sign-in, gateway, policy bundle, event upload).
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" doctor --data-dir "${CLAUDE_PLUGIN_DATA}" --venice-url '${user_config.venice_url}' --debug-log '${user_config.debug_log}')
---

Run this exact command once and report its output verbatim, inside a ```text code block so the Venice logo at the top keeps its shape. Do not change, add or drop any argument.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" doctor --data-dir "${CLAUDE_PLUGIN_DATA}" --venice-url '${user_config.venice_url}' --debug-log '${user_config.debug_log}'
```

If it reports that the Venice address is not set or invalid, tell the user to ask their Venice admin to set the
plugin's `venice_url` option in the managed settings to the Venice gateway URL with their tenant (for example
`https://agentic.us.venice.io/identity-gateway/<tenant-id>` in the US or
`https://agentic.eu.venice.io/identity-gateway/<tenant-id>` in the EU); no other check runs until it is fixed.
