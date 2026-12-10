# Security Policy / 安全策略

## Supported versions

Only the latest release on the `master` branch receives security fixes. Older releases are not patched.

| Version | Supported |
|---|---|
| latest `master` / latest Release | ✅ |
| older releases | ❌ |

## Reporting a vulnerability

**Please do not open a public issue for security problems.**

Report privately via GitHub's vulnerability reporting
(**Security → Report a vulnerability** on the repository page), or contact the maintainer directly
through the email listed on their GitHub profile.

Please include:

- the affected version or commit,
- the operating systems of both client and server,
- a proof of concept or the exact request/packet that triggers the issue,
- the impact you observed.

You can expect an initial response within a few days. If a fix is warranted, a patch release will be
issued and the reporter credited in the release notes unless they prefer otherwise.

## Known security boundaries

EasyRDP is designed for **trusted LANs**. Keep the following in mind before exposing it to any network:

- Video and file channels are **not encrypted** — only authentication is protected.
- The password never crosses the wire (PBKDF2 + HMAC challenge-response), but a compromised host can still be used to connect.
- LAN discovery answers private and loopback addresses only, and never leaks credentials.
- For anything beyond a trusted LAN, tunnel the traffic through WireGuard or IPsec.

## Reporting other bugs

For crashes, rendering glitches, transfer failures and similar problems, please use the
[bug report template](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=bug_report.yml) instead.
