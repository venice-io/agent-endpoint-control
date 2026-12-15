---
description: Sign in to Venice (opens your browser) and install the Venice Agent Endpoint Control program.
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" login --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --client-id '${user_config.client_id}')
---

Run this exact command once. Do not change, add or drop any argument.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/venice-endpoint-control" login --data-dir "${CLAUDE_PLUGIN_DATA}" --tenant '${user_config.tenant_id}' --venice-url '${user_config.venice_url}' --client-id '${user_config.client_id}'
```

It opens the Venice sign-in page in the browser, waits up to 100 seconds for the sign-in, then downloads the Venice
Agent Endpoint Control program for this plugin version, signed in as the user, and loads the organization's rules.

Report the result in a line or two, not the whole output:

- After a successful sign-in, say which tenant the user is signed in to (its `Signed in to <tenant>` line) and pass on
  its last line: run `/mcp` and reconnect `venice-identity-gateway` (or restart Claude Code). Pass on any other line
  that says what to do next, such as that the organization has published no rules yet.
- Do not repeat the sign-in link it prints. By the time you report, the sign-in has finished or timed out, and the
  link no longer works.
- If it says the sign-in timed out, the user can run `/venice-endpoint-control:login` again. If it says the plugin files
  look damaged, tell the user to reinstall the venice-endpoint-control plugin. If it says `venice_url` is required or
  invalid, tell the user to ask their Venice admin to set the plugin's `venice_url` option in the managed settings
  first (for example `https://agentic.us.venice.io`). For any other failure, report its error lines as printed.
