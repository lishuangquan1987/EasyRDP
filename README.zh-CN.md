<div align="center">

<img src="docs/images/cover.png" alt="EasyRDP — 自建 Windows 远程桌面" width="100%">

<h1>EasyRDP</h1>

<p><strong>自建 Windows 远程桌面。</strong>服务端运行在 <strong>Windows XP</strong>（.NET 4.0），客户端为 <strong>.NET 8 / WPF</strong>。<br/>
内网直连——没有中转、没有账号、不依赖云服务。</p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2AA786?style=flat-square" alt="许可证：MIT"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/releases/latest"><img src="https://img.shields.io/github/v/release/lishuangquan1987/EasyRDP?style=flat-square" alt="Release"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/stargazers"><img src="https://img.shields.io/github/stars/lishuangquan1987/EasyRDP?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/lishuangquan1987/EasyRDP/issues"><img src="https://img.shields.io/github/issues/lishuangquan1987/EasyRDP?style=flat-square" alt="Issues"></a>
  <img src="https://img.shields.io/badge/服务端-Windows%20XP%20%7C%207%20%7C%2010%20%7C%2011-2C6E9B?style=flat-square" alt="服务端：Windows XP / 7 / 10 / 11">
  <img src="https://img.shields.io/badge/客户端-Windows%2010%20%7C%2011%20%C2%B7%20.NET%208-6B5AA6?style=flat-square" alt="客户端：Windows 10 / 11 · .NET 8">
</p>

<p><sub><a href="README.md">English</a> · <strong>简体中文</strong></sub></p>

</div>

---

EasyRDP 是一套可以自己部署的远程桌面，专为那些被商业软件忽略的机器而生：

- **老设备**：服务端能跑在 Windows XP SP3 上，而系统自带的远程桌面不可用或被禁用。
- **隔离内网**：没有中转服务器、没有账号，数据不出内网。
- **真能干活**：文件传输与剪贴板各走独立通道，拷大文件不会把画面卡住。
- **少折腾**：服务端常驻托盘，客户端在同一网段能自动发现它。

## 界面

<img src="docs/images/client-browse.png" alt="EasyRDP 客户端：分组树、在线状态、最近使用、局域网发现" width="900">

<details>
<summary><strong>更多截图</strong></summary>

**已连接会话**——状态、FPS、编码方式与远程操作按钮。

<img src="docs/images/client-session.png" alt="EasyRDP 客户端已连接" width="900">

**服务端**——监听配置、会话列表与审计日志。

<img src="docs/images/server-main.png" alt="EasyRDP 服务端主界面" width="760">

</details>

## 特性

| 分类 | 说明 |
|---|---|
| **会话** | ZRLE 差分 + H.264 混合编码（按画面变化率自动切换）、光标形状/位置同步、分辨率自适应、断线自动重连（退避 1→10s） |
| **认证** | `Password`——PBKDF2 + HMAC-SHA256 挑战-响应，口令不出网；或 `Approve`——免密码，本机弹窗 Allow/Deny，60s 超时 |
| **文件与剪贴板** | 独立文件通道，双向、可拖拽、自适应调速；剪贴板同步文本/图片/文件，文件在粘贴时才真正传输 |
| **连接管理** | 分组树（拖拽归类）、搜索、最近使用、DPAPI 加密凭据、在线/离线状态 |
| **局域网发现** | 服务端通过 UDP 2001 广播；点 `Scan` 即可列出同网段机器，并与已保存的连接去重 |
| **服务端运维** | 托盘常驻、开机自启、启动即监听、会话列表（踢出 / 发送文件）、审计日志、内置自动更新 |

## 快速开始

### 1. 获取程序

从 [Releases](https://github.com/lishuangquan1987/EasyRDP/releases/latest) 下载：

| 文件 | 适用 |
|---|---|
| `EasyRDP-Client-<版本>-Setup.exe` | Windows 10 / 11 客户端，自包含，免装 .NET 运行时 |
| `EasyRDP-Server-<版本>-Setup.exe` | Windows 7 及以上服务端 |
| `EasyRDP-Server-<版本>-portable.zip` | **Windows XP 服务端**（Inno Setup 6 安装包最低支持 Win7） |

安装包部署到 `%LOCALAPPDATA%\EasyRDP\`，不需要管理员权限。

<details>
<summary><strong>或从源码构建</strong></summary>

需要 .NET SDK 8+（构建服务端还需 .NET Framework 4.0 参考程序集，安装 VS 或 Build Tools 即可）。

```bash
git clone --recursive https://github.com/lishuangquan1987/EasyRDP.git
cd EasyRDP
dotnet build src/EasyRDP.Server.Wpf/EasyRDP.Server.Wpf.csproj -c Release
dotnet build src/EasyRDP.Client.Wpf/EasyRDP.Client.Wpf.csproj -c Release
```

产物在 `src/EasyRDP.Server.Wpf/bin/Release/net40/` 与 `src/EasyRDP.Client.Wpf/bin/Release/net8.0-windows/`。
子模块缺失时执行 `git submodule update --init --recursive`。

</details>

### 2. 启动服务端

选择认证模式后点 `Start`：

- `AUTH = Password`：填写 `USER` / `PASS`，客户端使用相同凭据。
- `AUTH = Approve`：无需密码，有人连接时本机弹窗确认。

需要自动发现就勾选 `Discoverable`；勾选 `Listen on launch` 可开机后自动监听。

### 3. 客户端连接

- **自动发现**：点 `DISCOVERED` 旁边的 `Scan`，选一台机器，补齐凭据即可连接。
- **手动添加**：右上角 `+ Connection` → 填写名称 / 地址 / 端口 / 用户名 / 密码 → 保存并连接。

## 工作原理

```
EasyRDP/
├── src/EasyRDP.Core/        # 协议、编解码器、传输层、渲染管线（net40 / netstandard2.0 / net8.0）
├── src/EasyRDP.Server.Wpf/  # 服务端——net40，可运行于 Windows XP
├── src/EasyRDP.Client.Wpf/  # 客户端——net8.0-windows，WPF
├── src/Shared/              # 共享 WPF 样式与行为
├── EasyDesk/                # 子模块：截屏（BitBlt/DXGI）、键鼠注入、剪贴板
└── aly/                     # 子模块：自动更新（服务端 + 客户端 SDK）
```

<img src="docs/images/architecture.png" alt="EasyRDP 架构" width="100%">

画面、文件、剪贴板各走独立通道，文件传输会主动给画面让路：

<img src="docs/images/channels.png" alt="EasyRDP 通道与端口" width="100%">

## 快捷操作

| 操作 | 方式 |
|---|---|
| 全屏 / 退出 | `F11` / `Esc` |
| 发送文件 | 工具栏 `Send File`，或直接拖到远程画面 |
| 锁定远程桌面 | 工具栏 `Lock`（Win+L）；`Ctrl+Alt+Del` 无法模拟 |
| 切换远程窗口 | 工具栏 `Alt+Tab` |
| 释放卡住的按键 | 工具栏 `Reset Keys` |
| 查看连接详情 | 工具栏 `Details`——CPU/GPU/内存/OS、FPS、码率、RTT |
| 缩放 | `Cycle Zoom`：适应窗口 / 1:1（按 DPI 精确映射）/ 拉伸 |
| 跨端复制文件 | 本机复制，在远程桌面里粘贴，粘贴时才传输 |

## 端口与数据

| 用途 | 位置 |
|---|---|
| 会话 | TCP **2000**（可修改） |
| 局域网发现 | UDP **2001** |
| 客户端配置 | `%APPDATA%\EasyRDP\client\`，凭据经 DPAPI 加密 |
| 服务端配置 | `%APPDATA%\EasyRDP\server\settings.json` |
| 接收的文件 | 客户端 `下载\EasyRDP Received`；服务端 `我的文档\EasyRDP Received` |
| 审计日志 | 服务端 `Logs\audit-YYYY-MM-DD.log` |

## 安全说明

- 口令模式使用 **PBKDF2-HMAC-SHA256** 派生 + **HMAC** 挑战-响应，服务端常量时间比对，口令本身不出本机。
- 文件通道使用握手下发的 16 字节 token 鉴权，并校验来源 IP 与会话一致。
- 局域网发现只回显名称 / 端口 / 认证模式 / 是否已满，仅应答私网地址，限速 10 次/秒。
- ⚠️ **画面与文件通道本身未加密**。请只在可信内网或 VPN 中使用；需要保密时叠加 WireGuard / IPsec。

## 已知限制

仅支持 Windows（Linux/macOS 采集在 EasyDesk 路线图中）· 一次共享一块屏，可在会话中切换 · 无法模拟 `Ctrl+Alt+Del` · 无音频转发 · 局域网发现不跨广播域。

## 常见问题

<details>
<summary><strong>服务端真的能跑在 Windows XP 上？</strong></summary>

可以。服务端固定为 `net40` 单一目标，不使用 C# 6+ 语法。XP 上请用 `EasyRDP-Server-<版本>-portable.zip`，安装包最低支持 Windows 7。

</details>

<details>
<summary><strong>能穿透公网吗？</strong></summary>

不能，也没有中转。请自行搭建 VPN 或隧道（WireGuard、ZeroTier、frp），然后像在局域网里一样连接。

</details>

<details>
<summary><strong>和系统自带远程桌面相比，为什么用它？</strong></summary>

因为服务端能跑在 XP 上、不需要组策略与授权，并且自带文件/剪贴板同步与局域网发现。如果你本来就是域内 Win10/11 且已开启 RDP，用系统自带方案更省事。

</details>

<details>
<summary><strong>为什么 Scan 扫不到？</strong></summary>

发现基于 UDP 广播，只在同一广播域内有效。请确认服务端已勾选 `Discoverable`、UDP 2001 未被防火墙拦截；否则手动填写地址即可。

</details>

## 参与贡献

欢迎提交 Issue 与 PR，详见 [CONTRIBUTING.md](CONTRIBUTING.md)。
反馈问题时请附上两端 `Logs/` 目录的日志与复现步骤，画面问题最好附截图。

- [报告 Bug](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=bug_report.yml)
- [提出需求](https://github.com/lishuangquan1987/EasyRDP/issues/new?template=feature_request.yml)
- [安全问题](SECURITY.md)

## 许可证

[MIT](LICENSE) © 2026 lishuangquan1987

`remote desktop` · `self-hosted` · `Windows XP` · `LAN` · `RDP alternative` · `VNC alternative` · `ZRLE` · `H.264` · `.NET 8 WPF`
