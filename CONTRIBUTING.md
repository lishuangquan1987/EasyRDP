# 贡献指南 / Contributing

感谢你愿意改进 EasyRDP。这份说明能帮你少走弯路。

## 开始之前

- 先搜索 [Issues](https://github.com/lishuangquan1987/EasyRDP/issues)，避免重复提交。
- 较大的改动（新协议字段、编码器替换、目录重构）请先开 Issue 讨论，再动手写代码。
- 修复 Bug 时请尽量附上**复现步骤**和两端 `Logs/` 目录下的日志。

## 开发环境

- Windows 10 / 11 + .NET SDK 8+
- .NET Framework 4.0 参考程序集（安装 Visual Studio 或 Build Tools）
- `git clone --recursive`，子模块 `EasyDesk` 与 `aly` 必须就位

```bash
dotnet build src/EasyRDP.Core/EasyRDP.Core.csproj
dotnet build src/EasyRDP.Server.Wpf/EasyRDP.Server.Wpf.csproj -c Release
dotnet build src/EasyRDP.Client.Wpf/EasyRDP.Client.Wpf.csproj -c Release
```

## 硬性约束

1. **服务端保持 `net40` 单一目标**，不得引入 C# 6+ 语法（`?.`、字符串插值、`nameof`、表达式体成员等），否则 XP 上无法运行。
2. 不引入需要管理员权限或额外运行时的依赖。
3. 新增协议字段必须向后兼容，或在 `Protocol/` 中同步更新版本号与握手逻辑。
4. 提交信息使用 `feat:` / `fix:` / `docs:` / `refactor:` / `test:` 前缀，一句话说清改了什么。

## 提交 PR

1. Fork → 新建分支（`fix/xxx`、`feat/xxx`）。
2. 改动尽量聚焦一件事，避免夹带无关格式化。
3. 自测：服务端 + 客户端实际连一次，确认画面、键鼠、文件、剪贴板都正常。
4. PR 描述里写清「改了什么 / 为什么改 / 怎么验证的」，有界面变化请附截图。

## 提交 Issue

- Bug：使用 Bug 模板，附版本号、系统版本、复现步骤、日志。
- 需求：使用 Feature 模板，说明使用场景，而不只是「希望支持 X」。
- 安全问题：请勿公开披露，直接邮件联系作者（见 GitHub 主页）。
