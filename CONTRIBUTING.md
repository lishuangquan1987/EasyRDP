# Contributing

Thanks for improving EasyRDP. A few rules keep this project maintainable — please read them before opening a PR.

## Before you start

- Search the [issues](https://github.com/lishuangquan1987/EasyRDP/issues) first to avoid duplicates.
- For larger changes (new protocol fields, encoder replacement, layout refactors), open an issue to discuss before writing code.
- When fixing a bug, include **reproduction steps** and the logs from both `Logs/` directories.

## Development setup

- Windows 10 / 11 with .NET SDK 8+
- .NET Framework 4.0 reference assemblies (install Visual Studio or Build Tools)
- `git clone --recursive` — the `EasyDesk` and `aly` submodules must be present

```bash
dotnet build src/EasyRDP.Core/EasyRDP.Core.csproj
dotnet build src/EasyRDP.Server.Wpf/EasyRDP.Server.Wpf.csproj -c Release
dotnet build src/EasyRDP.Client.Wpf/EasyRDP.Client.Wpf.csproj -c Release
```

## Hard constraints

1. **The server stays on the single `net40` target.** No C# 6+ syntax (`?.`, string interpolation, `nameof`, expression-bodied members) — it must run on Windows XP.
2. No dependencies that require administrator rights or an extra runtime on the target machine.
3. New protocol fields must stay backward compatible, or bump the version and update the handshake in `Protocol/`.
4. Commit messages use `feat:` / `fix:` / `docs:` / `refactor:` / `test:` prefixes and say what changed in one line.

## Pull requests

1. Fork and create a branch (`fix/xxx`, `feat/xxx`).
2. Keep the change focused — no unrelated reformatting.
3. Test it: run the server and client, connect once, and check video, input, file transfer and clipboard.
4. Describe **what changed, why, and how you verified it**; attach screenshots for UI changes.

## Issues

- **Bug** — use the bug template: version, OS, steps, logs.
- **Feature** — use the feature template: describe the use case, not just the feature name.
- **Security** — do not disclose publicly; see [SECURITY.md](SECURITY.md).

---

# 中文说明

感谢你参与改进 EasyRDP。以下几点请务必遵守：

1. **服务端必须保持 `net40` 单一目标**，不得使用 C# 6+ 语法，否则无法在 Windows XP 上运行。
2. 不引入需要管理员权限或额外运行时的依赖。
3. 新增协议字段必须向后兼容，或同步更新版本号与握手逻辑。
4. 提交信息使用 `feat:` / `fix:` / `docs:` / `refactor:` / `test:` 前缀。

**提交 PR 前**：自测一次真实连接（画面、键鼠、文件、剪贴板），并在描述中写清「改了什么 / 为什么改 / 怎么验证的」，界面改动请附截图。

**提交 Issue**：Bug 请附版本号、系统版本、复现步骤与两端日志；需求请说明使用场景。安全问题请勿公开披露，见 [SECURITY.md](SECURITY.md)。
