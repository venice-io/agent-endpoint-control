---
description: Show recent Agent Endpoint Control decisions from the local monitor log (developer tool).
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" watch --data-dir "${CLAUDE_PLUGIN_DATA}" --last 30 --no-follow --no-color --monitoring:*)
---

Run this exact command once and show its output verbatim. Do not change, add or drop any argument, and do not summarize.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" watch --data-dir "${CLAUDE_PLUGIN_DATA}" --last 30 --no-follow --no-color --monitoring "${user_config.monitoring}"
```

If the output is empty, say the plugin program is not installed yet and to run `/venice-endpoint-control:login`. If the output says monitoring is off, tell the user to enable "Local decision monitor" (`monitoring`) in the venice-endpoint-control plugin settings, restart the Claude Code session, then run /venice-endpoint-control:monitor again.
