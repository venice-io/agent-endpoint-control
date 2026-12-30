---
name: login
description: Sign in to Venice (opens your browser) and install the Venice Agent Endpoint Control program.
---

Run this command once, with the full path of the user's home folder in place of `<home>`, and change nothing else:

```bash
"<home>/.venice/endpoint-control/cursor/plugin/bin/venice-endpoint-control" login --agent cursor
```

It needs the network and the user's keychain, so run it outside the sandbox. It opens the Venice sign-in page in the
browser, waits up to 100 seconds for the sign-in, then downloads the Venice Agent Endpoint Control program, signed in as
the user, and loads the organization's rules.

If it says there is no Venice URL yet, ask the user for the Venice URL their administrator gave them. Never guess one.
Then run the same command once more with ` --venice-url '<their URL>'` at its end.

Report the result in a line or two:

- After a successful sign-in, say which tenant the user is signed in to (its `Signed in to <tenant>` line), and pass on
  any line that says what to do next.
- Do not repeat the sign-in link it prints: by then it no longer works.
- If the file does not exist, the plugin's hooks have not run yet: tell the user to send a message in a new chat, then try
  again. If it still does not exist, tell them to check that the folder `~/.venice` can be written.
- If the command cannot run here, or the sign-in timed out, give the user the whole command to run in a terminal. For any
  other failure, report its error lines as printed.
