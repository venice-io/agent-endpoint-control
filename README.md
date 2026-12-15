# Venice plugins for Claude Code

This repository is a Claude Code marketplace. It holds one plugin, `venice-endpoint-control`.

## What the plugin is

`venice-endpoint-control` is Venice Agent Endpoint Control for Claude Code. It applies your organization's rules to the tool calls that Claude Code makes. It also reports agent activity to Venice, so your security team can see it.

## What you need

- A Venice tenant.
- Claude Code v2.1.295 or later, on macOS, Linux or Windows. On Windows, also Git for Windows. On Linux, a desktop session with a Secret Service keyring (for example GNOME Keyring or KWallet): the plugin keeps your sign-in (its refresh token) only in the system keyring, so it does not work under WSL, over SSH or in a container. A short-lived access token is cached in the plugin's data folder, readable only by you.

Your administrator sets the plugin up for your organization. The steps are in [docs/admin-setup.md](docs/admin-setup.md).

## Sign in

When you start Claude Code and are not signed in, the plugin opens the Venice sign-in page in your browser (on every session start while you are signed out). If nothing opens, run `/venice-endpoint-control:login`; it opens the same page. After you sign in, the plugin downloads its program and the rules load.

## How it gets its program

This repository holds no rules program. It holds only a small sign-in helper for each system, in `plugins/claude-code/bin/`. The plugin checks the helper against `checksums.txt`, which ships in the plugin, before it runs it.

After you sign in, the helper downloads the program from Venice and checks it against `checksums.txt` too. A helper that does not match is not run, and a downloaded program that does not match is deleted; neither is ever run. The helper and the program are not code-signed; `checksums.txt` is what vouches for them.

When a new plugin version arrives, the plugin downloads the matching program in the background. You do not sign in again.

## Report a problem

Contact your Venice representative.

## Security

To report a security vulnerability, follow [SECURITY.md](SECURITY.md). Please do not open a public issue for it.

## License

The plugin is proprietary software of Venice, free to install and use with a Venice account. See [LICENSE](LICENSE).
