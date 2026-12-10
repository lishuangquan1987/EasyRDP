<div align="center">

<img src="docs/images/cover.png" alt="EasyRDP — self-hosted Windows remote desktop" width="100%">

<h1>EasyRDP</h1>

<p><strong>Self-hosted Windows remote desktop.</strong> The server runs on <strong>Windows XP</strong> (.NET Framework 4.0), the client is <strong>.NET 8 / WPF</strong>.<br/>
Custom binary protocol (v5 challenge-response auth), hybrid ZRLE + H.264 encoding, dedicated file channel,
deferred clipboard transfer, live monitor switching and LAN auto-discovery.<br/>
Direct LAN connections only — no third-party cloud service involved.</p>

<p>
  <a href="https://github.com/lishuangquan1987/EasyRDP/releases/latest"><img src="https://img.shields.io/github/v/release/lishuangquan1987/EasyRDP?style=flat-square&color=2AA786" alt="Release"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/stargazers"><img src="https://img.shields.io/github/stars/lishuangquan1987/EasyRDP?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/commits/master"><img src="https://img.shields.io/github/last-commit/lishuangquan1987/EasyRDP?style=flat-square" alt="Last commit"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/issues"><img src="https://img.shields.io/github/issues/lishuangquan1987/EasyRDP?style=flat-square" alt="Issues"></a>
  <img src="https://img.shields.io/badge/Server-Windows%20XP%20%7C%207%20%7C%2010%20%7C%2011-2C6E9B?style=flat-square" alt="Server: Windows XP / 7 / 10 / 11">
  <img src="https://img.shields.io/badge/Client-Windows%2010%20%7C%2011%20%C2%B7%20.NET%208-6B5AA6?style=flat-square" alt="Client: Windows 10 / 11 · .NET 8">
</p>

<p><sub>English · <a href="README.md">简体中文</a></sub></p>

</div>

---

EasyRDP is a Windows remote desktop stack you can fully host yourself. It is built for situations like these:

- Factory floors, labs and back-office machines still running **Windows XP**, where the built-in Remote Desktop is unavailable or unwanted;
- **Air-gapped LANs** where no traffic may ever leave the network;
- Remote work that needs **file transfer and clipboard sync** without starving the video stream;
- A server that lives in the **tray, starts with Windows**, and clients that connect with one click.

## Screenshots

**Client · connection management**: group tree, presence, recents and discovered servers.

<img src="docs/images/client-browse.png" alt="EasyRDP client: group tree, presence, recents, LAN discovery" width="900">

**Client · connected session**: status, FPS, codec and remote actions.

<img src="docs/images/client-session.png" alt="EasyRDP client connected: status, FPS, codec and remote actions" width="900">

**Server · main window**: listener settings, sessions and audit log.

<img src="docs/images/server-main.png" alt="EasyRDP server: listener settings, sessions, audit log" width="760">

**Groups and search**　·　**Server listener settings and status**

<img src="docs/images/client-groups.png" alt="Group tree and search" width="380"> <img src="docs/images/server-config.png" alt="Server listener settings and status" width="600">

## Features

| Area | Details |
|---|---|
| **Session** | Live video (ZRLE delta + H.264 hybrid, switched automatically by on-screen change ratio), remote cursor shape/position sync, adaptive resolution, auto-reconnect with backoff (1→10s) |
| **Auth** | `Password` (PBKDF2 + HMAC-SHA256 challenge-response — the password never crosses the wire) or `Approve` (no password; a local Allow/Deny prompt with a 60s timeout) |
| **Connection management** | Group tree (drag and drop, context menu, search), connections saved with DPAPI-encrypted credentials, recents, detail panel, server presence and online/offline counters |
| **LAN discovery** | Server can advertise itself on UDP 2001; the client's `Scan` lists same-subnet servers, de-duplicates them against saved connections and adds them in one click |
| **File transfer** | Client → server and server → client; dedicated TCP channel with adaptive throttling (yields when video is backed up), 256KB blocks + sliding window, drag and drop onto the remote desktop |
| **Clipboard** | Text, images and files in both directions; files use *deferred rendering* — copying only sends metadata, the bytes move when you paste (separate channel, no video contention) |
| **Multi-monitor** | The server picks which display to capture, switchable during a session (encoder rebuilt, keyframe sent) |
| **Server operations** | Minimize to tray (closing the window keeps serving), start with Windows, listen on launch, session list (kick / send file), audit log |
| **Diagnostics & updates** | Connection detail panel (CPU/GPU/memory/OS, FPS, bitrate, resolution, RTT), built-in auto-update via aly |

## How it compares

| | EasyRDP | Built-in RDP | VNC | Commercial remote tools |
|---|---|---|---|---|
| Server OS | **XP SP3+** (.NET 4.0) | Version/edition and licensing limits | Needs a third-party server | Needs a vendor agent |
| Connection | Direct LAN | Requires open ports / Group Policy | Direct LAN | Through vendor relay servers |
| LAN discovery | Built-in (UDP 2001) | No | Usually not | Account-based |
| File transfer | Dedicated channel, both ways, drag and drop | Drive redirection | Usually extra setup | Yes |
| Clipboard file copy | Yes (deferred) | Partial | Generally no | Yes |
| Third-party dependency | **No** | No (but OS components) | No | **Yes** |
| Best for | LANs, legacy hardware, self-hosted ops | Domain remote desktop | Lightweight cross-platform viewing | Cross-network, unattended access |

> EasyRDP provides no relay. For cross-network access, bring your own VPN or tunnel (WireGuard, ZeroTier, ...) — that is what "no cloud" implies.

## Architecture

<img src="docs/images/architecture.png" alt="EasyRDP architecture: client, protocol and channels, server" width="100%">

```
EasyRDP/                       # monorepo
├── src/
│   ├── EasyRDP.Core/          # Protocol, codec wrappers, transport, render pipeline (net40 / netstandard2.0 / net8.0)
│   ├── EasyRDP.Server.Wpf/    # Server (net40, runs on Windows XP)
│   ├── EasyRDP.Client.Wpf/    # Client (net8.0-windows, WPF)
│   └── Shared/                # Shared WPF styles and behaviors
├── EasyDesk/                  # Submodule: desktop I/O (BitBlt/DXGI capture, input injection, cursor, clipboard)
├── aly/                       # Submodule: auto-update (server + client SDK)
├── docs/                      # Design notes and troubleshooting records
└── test/
```

Pipeline: `Capture → Encode → Transport → Decode → Render`, orchestrated by a Session.
The transport is pluggable (TCP / UDP / WebSocket implementations exist; TCP is the default).

### Video pipeline

<img src="docs/images/pipeline.png" alt="Video pipeline and adaptive encoding" width="100%">

### Authentication

<img src="docs/images/auth.png" alt="Two authentication modes: challenge-response and local approval" width="100%">

### Channels and ports

<img src="docs/images/channels.png" alt="Channels and ports: control stream, file channel, clipboard channel, LAN discovery" width="100%">

## Getting started

### Option 1: download a build

Grab the latest from [Releases](https://github.com/lishuangquan1987/EasyRDP/releases/latest):

| File | For |
|---|---|
| `EasyRDP-Client-<version>-Setup.exe` | Windows 10 / 11 client (self-contained, no .NET runtime needed) |
| `EasyRDP-Server-<version>-Setup.exe` | Windows 7 and newer servers |
| `EasyRDP-Server-<version>-portable.zip` | **Use this on Windows XP** (Inno Setup 6 installers require Win7+) |

Installers deploy to the user profile (`%LOCALAPPDATA%\EasyRDP\{Client|Server}`) and need no administrator rights.

### Option 2: build from source

#### Requirements

- **Server**: Windows XP SP3 or later + .NET Framework 4.0
- **Client**: Windows 10 / 11 + .NET 8 Desktop Runtime
- **Build**: .NET SDK 8+ (building the server also needs the .NET Framework 4.0 reference assemblies — install VS or Build Tools)

#### Build

```bash
git clone --recursive https://github.com/lishuangquan1987/EasyRDP.git
cd EasyRDP

dotnet build src/EasyRDP.Server.Wpf/EasyRDP.Server.Wpf.csproj -c Release
dotnet build src/EasyRDP.Client.Wpf/EasyRDP.Client.Wpf.csproj -c Release
```

Output:

- Server `src/EasyRDP.Server.Wpf/bin/Release/net40/`
- Client `src/EasyRDP.Client.Wpf/bin/Release/net8.0-windows/`

> If submodules are missing, run `git submodule update --init --recursive` first.

### First connection in 3 steps

**1. Start the server**, pick an auth mode and press `Start`:

- `AUTH = Password`: fill in `USER` / `PASS` (the client must use the same credentials)
- `AUTH = Approve`: no password; a local prompt appears, click `Allow`

Tick `Discoverable` for LAN auto-discovery, and `Listen on launch` to start listening after boot.

**2. Create a connection on the client**: launch the client → `+ Connection` (top right) →
name / address / port / username / password → save and connect.

**3. Or just discover it**: click `Scan` next to `DISCOVERED`; every advertising server on the
same subnet shows up (servers already configured are skipped). Click a card, fill in the credentials and connect.

## Using it

| Action | How |
|---|---|
| Fullscreen / leave fullscreen | `F11` / `Esc` |
| Send a file | Toolbar `Send File`, or drop the file onto the remote desktop |
| Lock the remote desktop | Toolbar `Lock` (Win+L); `Ctrl+Alt+Del` is a secure attention sequence and cannot be simulated |
| Switch remote windows | Toolbar `Alt+Tab` |
| Stuck keys | Toolbar `Reset Keys` (releases Ctrl/Alt/Shift/Win) |
| Connection details | Toolbar `Details` (CPU/GPU/memory/OS, FPS, bitrate, RTT, scaling) |
| Zoom modes | `Cycle Zoom`: fit / 1:1 (DPI-accurate) / stretch |
| Copy a file to the other side | Copy locally → paste inside the remote desktop (bytes move at paste time) |
| Minimize the server | Close the server window (it keeps serving); the tray menu offers Show / Start / Stop / Exit |

## Ports and data locations

| Purpose | Location |
|---|---|
| Business port | TCP **2000** (configurable in the server UI) |
| LAN discovery | UDP **2001** (silenced when `Discoverable` is off) |
| Client config | `%APPDATA%\EasyRDP\client\` (`connections.json` / `groups.json` / `recent.json`, passwords DPAPI-encrypted) |
| Server config | `%APPDATA%\EasyRDP\server\settings.json` |
| Received files | Client: `Downloads\EasyRDP Received`; server: `My Documents\EasyRDP Received` |
| Audit log | Server `Logs\audit-YYYY-MM-DD.log` (connect / disconnect / duration / auth failures / approvals / kicks / file transfers) |

## Security

- Password mode derives keys with **PBKDF2-HMAC-SHA256** and authenticates with an **HMAC** challenge-response; the password itself is never sent. The server compares in constant time, and the salt and iteration count are configurable.
- The file channel authenticates with a 16-byte token delivered during the handshake and checks that the source IP matches the session.
- LAN discovery only echoes **name / port / auth mode / capacity**, never credentials; it answers private and loopback addresses only, rate-limited to 10 requests per second.
- ⚠️ **The video and file channels are not encrypted.** Use EasyRDP only on a trusted LAN or over a VPN.

## Known limitations

- Windows-only server and client; Linux/macOS capture is on the EasyDesk roadmap.
- One display at a time (switchable during a session, no multi-monitor spanning).
- `Ctrl+Alt+Del` cannot be simulated (Windows secure attention sequence).
- LAN discovery relies on the broadcast domain: other subnets, VPNs and cloud hosts are usually invisible (add the address manually).
- On Windows 11, clipboard-history tools may read the clipboard eagerly when a file is copied, shortening the deferred-transfer behaviour (XP / 7 / 10 are unaffected).
- No audio forwarding.

## FAQ

<details>
<summary><strong>Can Windows XP really act as the server?</strong></summary>

Yes. The server only needs .NET Framework 4.0 (available on XP SP3) and is built as a single `net40` target with no C# 6+ syntax. On XP use `EasyRDP-Server-<version>-portable.zip`; the Inno Setup 6 installer requires Windows 7 or newer.

</details>

<details>
<summary><strong>Can the client run on XP or Windows 7?</strong></summary>

No. The client targets .NET 8 / WPF and needs Windows 10 / 11 with the .NET 8 Desktop Runtime. The typical pairing is a modern client talking to a legacy server.

</details>

<details>
<summary><strong>Does it work over the internet?</strong></summary>

No, and there is no relay. EasyRDP only connects directly on a LAN. For cross-network access, build your own VPN or tunnel (WireGuard, ZeroTier, frp, ...) and use the tunnel address like a LAN address.

</details>

<details>
<summary><strong>Is the video or file traffic encrypted?</strong></summary>

No. Only authentication is protected (password never leaves the machine, challenge-response, constant-time comparison). The video stream and file channel are not encrypted, so use a trusted LAN or VPN, or add network-layer encryption such as WireGuard or IPsec.

</details>

<details>
<summary><strong>Why does Scan not find my server?</strong></summary>

Discovery uses UDP broadcasts, which stay inside one broadcast domain. Other subnets, VPNs and cloud hosts usually never answer. Also check that `Discoverable` is ticked and UDP 2001 is not blocked by a firewall. If it still fails, enter the address manually.

</details>

<details>
<summary><strong>Does copying a large file stall the remote desktop?</strong></summary>

Files and video use separate channels. The file channel throttles itself and yields whenever video is backed up, and clipboard file copies use deferred rendering — copying sends metadata only, the bytes are downloaded when you paste.

</details>

<details>
<summary><strong>Why use EasyRDP instead of built-in RDP?</strong></summary>

Three reasons: the server runs on Windows XP; there is no Group Policy, port opening or licensing to manage; and file/clipboard sync plus LAN discovery are built in. If you already run Win10/11 machines on a domain with RDP enabled, the built-in solution is simpler.

</details>

## Development

```bash
# Core library only (three target frameworks)
dotnet build src/EasyRDP.Core/EasyRDP.Core.csproj

# EasyDesk submodule tests: they really move the mouse / keyboard / clipboard, keep the machine idle
dotnet test EasyDesk/test/EasyDesk.Windows.Tests/EasyDesk.Windows.Tests.csproj
```

- The server must stay on the single `net40` target (XP compatibility) — no C# 6+ syntax.
- Design notes: `docs/EasyRDP-Abstraction-Layers-Design.md`; troubleshooting: `docs/EasyRDP-Troubleshooting.md`.
- See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a PR.

## Releases and installers

Publishing a GitHub Release (tag like `v1.2.3`) triggers
[`.github/workflows/release.yml`](.github/workflows/release.yml):

1. Build the client (self-contained win-x64, no .NET runtime required) and the server (net40) on `windows-latest`;
2. Produce `EasyRDP-Client-<version>-Setup.exe` and `EasyRDP-Server-<version>-Setup.exe` with Inno Setup;
3. Also produce `EasyRDP-Server-<version>-portable.zip` (**use this on Windows XP**;
   Inno Setup 6 installers require Windows 7 or later);
4. Upload everything to both Actions Artifacts and the Release.

Installers deploy to the user profile (`%LOCALAPPDATA%\EasyRDP\{Client|Server}`) and need no administrator
rights — the server log and the updater both write inside the program directory.
Uninstalling keeps connections and audit logs under `%APPDATA%\EasyRDP`.

The workflow can also be run manually from the Actions tab (`workflow_dispatch`) with a version number for pre-release validation.

## Feedback

Issues and PRs are welcome. Attach the server and client logs (`Logs/`) plus reproduction steps;
for rendering problems, a screenshot or recording helps a lot.

- [Report a bug](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=bug_report.md)
- [Request a feature](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=feature_request.md)

## Keywords

`remote desktop` · `self-hosted remote desktop` · `Windows XP remote desktop` · `LAN remote control` ·
`RDP alternative` · `VNC alternative` · `.NET 8 WPF` · `ZRLE` · `H.264` · `desktop sharing` ·
`file transfer` · `clipboard sync` · `open source remote control`

## License

The repository currently ships **without an open-source license**. Until one is added, all rights are reserved:
you may read, learn from and fork it for reference, but please contact the author before redistributing or using it commercially.
