# Venice Agent Endpoint Control

Venice Agent Endpoint Control applies your organization's rules to the tool calls that coding agents make. It also reports agent activity to Venice, so your security team can see it.

This repository holds its plugin for each supported coding agent:

| Coding agent | Plugin |
| --- | --- |
| Claude Code | `venice-endpoint-control`, in [plugins/claude-code](plugins/claude-code) |

Your administrator sets the plugin up for your organization. The steps, and how the plugin works, are in [docs/admin-setup.md](docs/admin-setup.md).

## Claude Code

### What you need

- A Venice tenant.
- Claude Code v2.1.295 or later, on macOS or Linux. Linux needs a desktop session with a system keyring.
- Windows is not supported. On Windows laptops your organization's rules are not applied.

### Sign in

When you start Claude Code and are not signed in, the plugin opens the Venice sign-in page in your browser. If nothing opens, run `/venice-endpoint-control:login`; it opens the same page. After you sign in, your organization's rules apply.

## Report a problem (not a security issue)

Contact your Venice representative.

## Security

To report a security vulnerability, follow [SECURITY.md](SECURITY.md). Please do not open a public issue for it.

## License

The plugin is proprietary software of Venice, free to install and use with a Venice account. See [LICENSE](LICENSE).
