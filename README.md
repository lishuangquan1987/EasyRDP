<div align="center">

<img src="docs/images/cover-en.png" alt="EasyRDP — self-hosted Windows remote desktop" width="100%">

<h1>EasyRDP</h1>

<p><strong>Self-hosted Windows remote desktop.</strong> Server runs on <strong>Windows XP</strong> (.NET 4.0), client on <strong>.NET 8 / WPF</strong>.<br/>
Direct LAN connections — no relay, no account, no cloud.</p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2AA786?style=flat-square" alt="License: MIT"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/releases/latest"><img src="https://img.shields.io/github/v/release/lishuangquan1987/EasyRDP?style=flat-square" alt="Release"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/stargazers"><img src="https://img.shields.io/github/stars/lishuangquan1987/EasyRDP?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/issues"><img src="https://img.shields.io/github/issues/lishuangquan1987/EasyRDP?style=flat-square" alt="Issues"></a>
  <img src="https://img.shields.io/badge/Server-Windows%20XP%20%7C%207%20%7C%2010%20%7C%2011-2C6E9B?style=flat-square" alt="Server: Windows XP / 7 / 10 / 11">
  <img src="https://img.shields.io/badge/Client-Windows%2010%20%7C%2011%20%C2%B7%20.NET%208-6B5AA6?style=flat-square" alt="Client: Windows 10 / 11 · .NET 8">
</p>

<p><sub><strong>English</strong> · <a href="README.zh-CN.md">简体中文</a></sub></p>

</div>

---

EasyRDP is a remote desktop you can host yourself, built for the machines commercial tools forgot:

- **Legacy machines** — the server runs on Windows XP SP3, where built-in RDP is unavailable or locked down.
- **Air-gapped LANs** — no relay servers, no accounts, nothing leaves the network.
- **Real work** — file transfer and clipboard sync use their own channels, so a big copy never stalls the screen.
- **Zero friction** — the server lives in the tray, and clients find it automatically on the LAN.

## Screenshot

<img src="docs/images/client-browse.png" alt="EasyRDP client: group tree, presence, recents, LAN discovery" width="900">

<details>
<summary><strong>More screenshots</strong></summary>

**Connected session** — status, FPS, codec and remote actions.

<img src="docs/images/client-session.png" alt="EasyRDP client connected" width="900">

**Server** — listener settings, sessions and audit log.

<img src="docs/images/server-main.png" alt="EasyRDP server main window" width="760">

</details>

## Features

| Area | Details |
|---|---|
| **Session** | ZRLE delta + H.264 hybrid encoding (switched by on-screen change ratio), cursor shape/position sync, adaptive resolution, auto-reconnect (1→10s backoff) |
| **Auth** | `Password` — PBKDF2 + HMAC-SHA256 challenge-response, the password never crosses the wire; or `Approve` — no password, local Allow/Deny prompt with a 60s timeout |
| **Files & clipboard** | Dedicated file channel, both directions, drag and drop, adaptive throttling; clipboard syncs text / images / files, and file copies are deferred until you paste |
| **Connections** | Group tree with drag and drop, search, recents, DPAPI-encrypted credentials, online/offline presence |
| **LAN discovery** | Servers advertise on UDP 2001; `Scan` lists every same-subnet machine and de-duplicates it against saved connections |
| **Operations** | Tray-resident server, start with Windows, listen on launch, session list (kick / send file), audit log, built-in auto-update |

## Quick start

### 1. Get the binaries

Download from [Releases](https://github.com/lishuangquan1987/EasyRDP/releases/latest):

| File | For |
|---|---|
| `EasyRDP-Client-<version>-Setup.exe` | Windows 10 / 11 client — self-contained, no .NET runtime needed |
| `EasyRDP-Server-<version>-Setup.exe` | Windows 7 or newer server |
| `EasyRDP-Server-<version>-portable.zip` | **Windows XP server** (Inno Setup 6 installers need Win7+) |

Installers deploy to `%LOCALAPPDATA%\EasyRDP\` and need no administrator rights.

<details>
<summary><strong>Or build from source</strong></summary>

Requires .NET SDK 8+ (plus the .NET Framework 4.0 reference assemblies — install VS or Build Tools).

```bash
git clone --recursive https://github.com/lishuangquan1987/EasyRDP.git
cd EasyRDP
dotnet build src/EasyRDP.Server.Wpf/EasyRDP.Server.Wpf.csproj -c Release
dotnet build src/EasyRDP.Client.Wpf/EasyRDP.Client.Wpf.csproj -c Release
```

Output: `src/EasyRDP.Server.Wpf/bin/Release/net40/` and `src/EasyRDP.Client.Wpf/bin/Release/net8.0-windows/`.
If the submodules are missing: `git submodule update --init --recursive`.

</details>

### 2. Start the server

Pick an auth mode and press `Start`:

- `AUTH = Password` — set `USER` / `PASS`; the client must use the same credentials.
- `AUTH = Approve` — no password; a local prompt appears when someone connects.

Tick `Discoverable` for LAN discovery and `Listen on launch` to start serving after boot.

### 3. Connect from the client

- **Discovered**: click `Scan` next to `DISCOVERED`, pick a machine, fill in the credentials, connect.
- **Manual**: `+ Connection` (top right) → name / address / port / username / password → save and connect.

## How it works

```
EasyRDP/
├── src/EasyRDP.Core/        # Protocol, codecs, transport, render pipeline (net40 / netstandard2.0 / net8.0)
├── src/EasyRDP.Server.Wpf/  # Server — net40, runs on Windows XP
├── src/EasyRDP.Client.Wpf/  # Client — net8.0-windows, WPF
├── src/Shared/              # Shared WPF styles and behaviors
├── EasyDesk/                # Submodule: capture (BitBlt/DXGI), input injection, clipboard
└── aly/                     # Submodule: auto-update (server + client SDK)
```

<img src="docs/images/architecture-en.png" alt="EasyRDP architecture" width="100%">

Video, files and clipboard each get their own channel, so a file transfer yields to the screen instead of competing with it:

<img src="docs/images/channels-en.png" alt="EasyRDP channels and ports" width="100%">

## Shortcuts

| Action | How |
|---|---|
| Fullscreen / exit | `F11` / `Esc` |
| Send a file | Toolbar `Send File`, or drop it onto the remote desktop |
| Lock remote desktop | Toolbar `Lock` (Win+L) — `Ctrl+Alt+Del` cannot be simulated |
| Switch remote windows | Toolbar `Alt+Tab` |
| Release stuck keys | Toolbar `Reset Keys` |
| Connection details | Toolbar `Details` — CPU/GPU/memory/OS, FPS, bitrate, RTT |
| Zoom | `Cycle Zoom`: fit / 1:1 (DPI-accurate) / stretch |
| Copy a file across | Copy locally, paste inside the remote desktop — bytes move at paste time |

## Ports and data

| Purpose | Location |
|---|---|
| Session | TCP **2000** (configurable) |
| LAN discovery | UDP **2001** |
| Client config | `%APPDATA%\EasyRDP\client\` — credentials DPAPI-encrypted |
| Server config | `%APPDATA%\EasyRDP\server\settings.json` |
| Received files | Client: `Downloads\EasyRDP Received`; server: `My Documents\EasyRDP Received` |
| Audit log | Server `Logs\audit-YYYY-MM-DD.log` |

## Security

- Password mode uses **PBKDF2-HMAC-SHA256** derivation plus an **HMAC** challenge-response, with constant-time comparison; the password never leaves the machine.
- The file channel authenticates with a 16-byte handshake token and checks the source IP against the session.
- LAN discovery echoes only name / port / auth mode / capacity, answers private addresses only, and is rate-limited to 10 requests per second.
- ⚠️ **Video and file channels are not encrypted.** Use EasyRDP on a trusted LAN or over a VPN; add WireGuard/IPsec if you need confidentiality.

## Limitations

Windows only (Linux/macOS capture is on the EasyDesk roadmap) · one display at a time, switchable mid-session · no `Ctrl+Alt+Del` · no audio forwarding · discovery stays inside the broadcast domain.

## FAQ

<details>
<summary><strong>Can the server really run on Windows XP?</strong></summary>

Yes — it targets `net40` only and avoids C# 6+ syntax. On XP, use `EasyRDP-Server-<version>-portable.zip`; the installer requires Windows 7 or newer.

</details>

<details>
<summary><strong>Does it work over the internet?</strong></summary>

No, and there is no relay. Bring your own VPN or tunnel (WireGuard, ZeroTier, frp), then connect as if you were on the LAN.

</details>

<details>
<summary><strong>Why use it instead of built-in RDP?</strong></summary>

Because the server runs on XP, needs no Group Policy or licensing, and ships file/clipboard sync plus LAN discovery. If you already have domain-joined Win10/11 with RDP enabled, the built-in option is simpler.

</details>

<details>
<summary><strong>Why does Scan find nothing?</strong></summary>

Discovery uses UDP broadcasts, which stay in one broadcast domain. Check that `Discoverable` is on and UDP 2001 is not firewalled — otherwise add the address manually.

</details>

## Contributing

Issues and pull requests are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).
Please attach the logs from both `Logs/` directories and reproduction steps; a screenshot helps with rendering bugs.

- [Report a bug](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=bug_report.yml)
- [Request a feature](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=feature_request.yml)
- [Security issues](SECURITY.md)

## License

[MIT](LICENSE) © 2026 lishuangquan1987

`remote desktop` · `self-hosted` · `Windows XP` · `LAN` · `RDP alternative` · `VNC alternative` · `ZRLE` · `H.264` · `.NET 8 WPF`
