---
description: Sign in to Venice (opens your browser) and install the Venice Agent Endpoint Control program.
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" login --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --client-id '${user_config.client_id}')
---

Run this exact command once and report its output verbatim. Do not change, add or drop any argument.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" login --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --client-id '${user_config.client_id}'
```

It opens the Venice sign-in page in the browser and prints the link too, in case the browser did not open; tell the
user to open that link if they see no sign-in page. It waits up to 100 seconds for the sign-in, then downloads the
Venice Agent Endpoint Control program for this plugin version, signed in as the user, and loads the organization's rules.

If it says the sign-in timed out, the user can run `/venice-endpoint-control:login` again. If it says the plugin files look
damaged, tell the user to reinstall the venice-endpoint-control plugin. If it says `venice_url` is required or
invalid, tell the user to ask their Venice admin to set the plugin's `venice_url` option in the managed settings first
(for example `https://agentic.us.venice.io`). After a successful sign-in, pass on its last line: run `/mcp` and
reconnect `venice-identity-gateway` (or restart Claude Code).
