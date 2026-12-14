---
description: Check Venice Agent Endpoint Control setup (Venice address, sign-in, gateway, policy bundle, event upload).
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" doctor --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --monitoring '${user_config.monitoring}')
---

Run this exact command once and report its output verbatim. Do not change, add or drop any argument.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" doctor --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --monitoring '${user_config.monitoring}'
```

If it reports that the Venice address is not set or invalid, tell the user to ask their Venice admin to set the
plugin's `venice_url` option in the managed settings (for example `https://agentic.us.venice.io` in the US or
`https://agentic.eu.venice.io` in the EU); no other check runs until it is fixed.
