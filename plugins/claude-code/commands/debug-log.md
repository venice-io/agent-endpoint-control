---
description: Show recent Agent Endpoint Control decisions from the local debug log (for Venice support).
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" watch --data-dir "${CLAUDE_PLUGIN_DATA}" --last 30 --no-follow --no-color --debug-log:*)
---

Run this exact command once and show its output verbatim. Do not change, add or drop any argument, and do not summarize.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" watch --data-dir "${CLAUDE_PLUGIN_DATA}" --last 30 --no-follow --no-color --debug-log "${user_config.debug_log}"
```

If the output is empty, say the plugin program is not installed yet and to run `/venice-endpoint-control:login`. If the output says the debug log is off, tell the user to turn on "Debug log" (`debug_log`) in the venice-endpoint-control plugin settings (/plugin), restart the Claude Code session, then run /venice-endpoint-control:debug-log again.
