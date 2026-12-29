# Set up Venice Agent Endpoint Control for your organization

This guide is for the administrator who rolls out the `venice-endpoint-control` plugin to Claude Code users.

## 1. What you need

- Your Venice gateway URL: your region's Venice address followed by `/identity-gateway/` and your Venice tenant ID. It is the same URL you use for the Venice MCP connector. The plugin uses its address for the sign-in discovery, the program download, your rules and reporting, and its tenant ID to choose which tenant's rules apply and where reports go:
  - US: `https://agentic.us.venice.io/identity-gateway/<tenant-id>`
  - EU: `https://agentic.eu.venice.io/identity-gateway/<tenant-id>`
- Claude Code v2.1.295 or later on each laptop, on macOS or Linux. Windows is not supported. On Windows laptops your rules are not applied.
- On Linux, a desktop session with a Secret Service keyring (for example GNOME Keyring or KWallet), and a browser on the same machine. The plugin keeps the user's long-lived Venice sign-in (the refresh token) only in the system keyring, never in a plain file, so it cannot sign in under WSL, over SSH, in a dev container or in Codespaces: `/venice-endpoint-control:login` stops at once with "Linux needs a Secret Service keyring (for example GNOME Keyring or KWallet) to store your Venice sign-in". On macOS the sign-in is kept in the login keychain. The short-lived access token is cached in `~/.venice/endpoint-control` (after an update from an earlier version, also in the plugin's data folder), readable only by the user.

## 2. Install for the whole organization

Use managed settings. Paste the block below into one of:

- Claude for Teams or Enterprise: on claude.ai, Organization settings → Claude Code → Managed settings.
- The managed-settings file, sent to each laptop by your device-management tool:
  - macOS: `/Library/Application Support/ClaudeCode/managed-settings.json`
  - Linux: `/etc/claude-code/managed-settings.json`

This is the US block. Replace both `<tenant-id>` with your Venice tenant ID.

```json
{
  "extraKnownMarketplaces": {
    "venice": { "source": { "source": "github", "repo": "venice-io/agent-endpoint-control" }, "autoUpdate": true }
  },
  "enabledPlugins": { "venice-endpoint-control@venice": true },
  "pluginConfigs": {
    "venice-endpoint-control@venice": {
      "options": {
        "venice_url": "https://agentic.us.venice.io/identity-gateway/<tenant-id>",
        "debug_log": false
      }
    }
  },
  "allowManagedMcpServersOnly": true,
  "allowedMcpServers": [ { "serverUrl": "https://agentic.us.venice.io/identity-gateway/<tenant-id>" } ]
}
```

In the EU, use `https://agentic.eu.venice.io/identity-gateway/<tenant-id>` for both `venice_url` and the `serverUrl`.

- `extraKnownMarketplaces` adds this repository as the `venice` marketplace, and `"autoUpdate": true` keeps the plugin up to date.
- `enabledPlugins` turns the plugin on for every user.
- `pluginConfigs` sets the plugin's options. List both: `venice_url` has no default, and Claude Code does not apply a plugin's default values to a plugin installed through managed settings anyway. `venice_url` must be the whole gateway URL with the tenant ID; a plugin set to the address alone (`https://agentic.us.venice.io`) says at each Claude Code start that it is not configured. `debug_log` turns on a local log, on the laptop only, of why each tool call was allowed or blocked (`/venice-endpoint-control:debug-log` shows it); leave it `false` unless Venice support asks.
- `allowManagedMcpServersOnly` and `allowedMcpServers` let users connect only the MCP servers in the list. The list names only your own tenant's Venice MCP connector. They block no other tool. Add the other MCP servers your organization approves to `allowedMcpServers`.
- Venice's **Never bypass Venice Gateway** setting (on by default) makes the plugin deny any MCP server tool that is not behind the Venice Gateway. It does not block commands or web requests: your endpoint rules decide those. With no rules, every command and web request runs and only `mcp__*` tools are checked, so an MCP server reached through the shell (`npx`, `claude mcp`, `curl`) needs a deny rule. No rule blocks a file read or write; they are recorded. While its program runs, the plugin also denies a call that clearly changes its own files. It does not see a change made by a script or by another program.
- When an admin suspends a session or a user in Venice, the plugin denies all their tool calls until the admin resumes them. Only the plugin's own login, doctor and report commands still run. The user must be signed in, with the program installed, and the laptop must be able to reach Venice: while it cannot, your rules decide as usual.

The plugin sends the user's Venice token only to the Venice address and tenant the user signed in at. If `venice_url` changes after the sign-in (an edited setting, a project's settings file, a command run with other arguments), the plugin sends no token to the new address or tenant: the user counts as signed out there until they sign in again. A user can still change the options and sign in at another address on purpose, which is why the options belong in managed settings.

## 3. Install for some users

Pick one:

- Use your device-management tool to send the file to a group of devices.
- Use Claude Enterprise group targeting.
- Ask users to install it themselves, as below.

### Without device management

Use this for a trial only. A user who installs the plugin this way can disable it, remove it or point it at another tenant.

Each user installs the plugin once, on their own laptop. Claude Code in the terminal, the Claude Desktop app's Code tab (local sessions) and the VS Code extension share the same settings, so the plugin works in all three. In a terminal, the user runs (with your tenant ID; EU tenants use `agentic.eu.venice.io`):

```
claude plugin marketplace add venice-io/agent-endpoint-control
claude plugin install venice-endpoint-control@venice --config venice_url=https://agentic.us.venice.io/identity-gateway/<tenant-id>
```

Then they restart Claude Code (or the Desktop app). Desktop app users run the same two commands in a terminal; the plugin then appears in the Code tab.

From inside Claude Code instead: `/plugin marketplace add venice-io/agent-endpoint-control`, then `/plugin install venice-endpoint-control@venice`, and enter `venice_url` when asked. To change it later: `/plugin configure venice-endpoint-control@venice`.

Installed this way, the plugin does not update on its own: users run `claude plugin marketplace update venice` to get a new version. The plugin is not available in the Desktop app's WSL or cloud sessions.

## 4. First use

When a user starts Claude Code and is not signed in yet, the plugin opens the Venice sign-in page in the browser on its own (on every session start while the user is signed out, and only in an interactive session on a machine with a browser, not in `claude -p`, CI or over SSH). Users can also run `/venice-endpoint-control:login` at any time; it opens the same page and waits for the user to sign in. The plugin then downloads its program and loads your rules. The plugin checks the program it downloads against checksums published with the plugin before installing it. A file that does not match is deleted. Then the user runs `/venice-endpoint-control:doctor` to check that everything works.

Until a user signs in, the plugin applies no rules on that laptop and shows a reminder to sign in at each Claude Code start, or says the sign-in page is opening. Check in Venice which users have signed in.

## 5. Updates

Updates are downloaded in the background and apply at the following Claude Code start. Users do not sign in again.

**After an update, tool calls run without your rules until the plugin has installed its new program.** The plugin downloads the program in the background when Claude Code starts, and shows a notice that it is updating. If the download fails, for example offline, calls stay unchecked until it works.

To pin a version, pin the marketplace to the full commit SHA of the release you reviewed. Add `"ref"` with the 40-character SHA to the github source:

```json
{ "source": "github", "repo": "venice-io/agent-endpoint-control", "ref": "<full commit SHA>" }
```

A marketplace pinned to a commit SHA needs Claude Code v2.1.324 or later on every laptop; older versions cannot load it. To move to a newer release, change the SHA.

## 6. Network

Laptops need HTTPS access to:

- your Venice address, `agentic.us.venice.io` (US) or `agentic.eu.venice.io` (EU): sign-in discovery, the Venice MCP gateway, rules, reporting and the program download link;
- the Venice sign-in page that `/venice-endpoint-control:login` opens;
- `storage.googleapis.com`, where the program is downloaded from through a short-lived link.

The sign-in helper and the program reach these through a proxy only when `HTTPS_PROXY` (and `NO_PROXY`) is set in the environment Claude Code runs in. They do not read a PAC file.

If a proxy inspects TLS, its root certificate must be in the system certificate store.


## 7. What is sent to Venice

Everything goes to your Venice address over HTTPS, with the user's Venice token. Event uploads are batched and gzip-compressed.

- **The device**, with every upload: a random device ID the plugin creates, the host name, the operating system and CPU type, and the plugin version.
- **The app the plugin runs in** (for example Claude Code or Claude Desktop), with every event and session start.
- **Each session start**: the Claude Code session ID, how the session started (new, resumed), the working folder and the start time.
- **Each tool call** Claude makes (a call the Venice gateway records itself, an allowed `find_tools` or `call_tool`, is not sent again): the time, the Claude Code session and Venice session IDs, the agent or subagent, the tool name, the working folder, and what the plugin read from the call:
  - for a command (Bash): the programs it runs, each program's arguments as typed, the hosts and URL paths (without the query) it calls and the HTTP method, whether it could be read at all. A URL typed in a command is part of its arguments, query string included. Credentials in known formats, such as authorization headers, password and token flags, and secret-named environment variables, are masked as `***` in commands, arguments and URL paths before anything is stored or sent. Masking covers known credential formats only;
  - for a web request: the host, URL path (without the query) and method;
  - for a file tool: the file paths, whether it writes, and whether the path is outside the project folder;
  - for an MCP tool: the server and tool name.

  Then the decision (allowed, asked or denied, and the rule that decided), how long the plugin took to make it, and the rules version.
- **Each tool result**: whether it succeeded and how long it took. Never the tool's output or error text, and never file contents; the one thing read from an output is the Venice session ID in a Venice gateway reply.
- **Each prompt the user submits**: only its SHA-256 hash. The prompt text is not sent.
- **Errors** in the plugin itself (for example a changed rules file, or the user being signed out), as a short reason code.

Commands, paths and hosts, together with the host name and working folder, can be personal data. Review them under your privacy policy before you roll out.

## 8. Scope

Agent Endpoint Control is a guardrail for what coding agents run on a laptop. Use it alongside your endpoint security, not instead of it.

- It applies to Claude Code.
- Windows is not supported. On Windows laptops your rules are not applied.
- Claude Code running over SSH, in dev containers, Codespaces or WSL is not checked.
- Until a user signs in, your rules are not applied on that laptop.
- After an update, your rules are not applied until the new program is installed (section 5).
- If the plugin cannot answer in time, the tool call goes ahead.
- It does not protect itself from a user, or a process running as the user, that removes or disables the plugin.
