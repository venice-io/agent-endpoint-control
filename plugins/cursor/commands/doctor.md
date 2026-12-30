---
name: doctor
description: Check Venice Agent Endpoint Control setup (Cursor hooks, sign-in, gateway, policy bundle, event upload).
---

Run this command once, with the full path of the user's home folder in place of `<home>`, and change nothing else. It
needs the network and the user's keychain, so run it outside the sandbox.

```bash
"<home>/.venice/endpoint-control/cursor/plugin/bin/venice-endpoint-control" doctor --agent cursor
```

Report its output as printed, inside a ```text code block so the Venice logo at the top keeps its shape. If the file does
not exist, the plugin's hooks have not run yet: tell the user to send a message in a new chat, then try again. If it still
does not exist, tell them to check that the folder `~/.venice` can be written.
