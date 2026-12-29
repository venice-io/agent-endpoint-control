# Venice Agent Endpoint Control

Venice Agent Endpoint Control applies your organization's rules to the tool calls that coding agents make. It also reports agent activity to Venice, so your security team can see it.

This repository holds what each supported coding agent needs:

| Coding agent | What it uses |
| --- | --- |
| Claude Code | `venice-endpoint-control`, in [plugins/claude-code](plugins/claude-code) |
| Cursor | No plugin: your administrator installs managed hooks, which run the starter in [starter](starter) |

Your administrator sets it up for your organization. The steps, and how it works, are in [docs/admin-setup.md](docs/admin-setup.md).

## Claude Code

### What you need

- A Venice tenant.
- Claude Code v2.1.295 or later, on macOS or Linux. Linux needs a desktop session with a system keyring.
- Windows is not supported. On Windows laptops your organization's rules are not applied.

### Sign in

When you start Claude Code and are not signed in, the plugin opens the Venice sign-in page in your browser. If nothing opens, run `/venice-endpoint-control:login`; it opens the same page. After you sign in, your organization's rules apply.

## Cursor

Cursor's desktop app and the `cursor-agent` command line are covered, on macOS and Linux. The `grok` command line is not covered. Your administrator gives you the command to sign in, which you run in a terminal. Run it once even if you already signed in for Claude Code: it installs the program that Cursor's hooks run. Until you run it, Cursor's calls are not checked against your organization's rules.

## Report a problem (not a security issue)

Contact your Venice representative.

## Security

To report a security vulnerability, follow [SECURITY.md](SECURITY.md). Please do not open a public issue for it.

## License

The plugin is proprietary software of Venice, free to install and use with a Venice account. See [LICENSE](LICENSE).
