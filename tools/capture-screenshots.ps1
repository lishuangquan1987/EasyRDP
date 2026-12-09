# 抓取 EasyRDP 界面截图（在 Windows 上运行）
#
#   用法（仓库根目录）：
#     powershell -ExecutionPolicy Bypass -File tools\capture-screenshots.ps1 `
#         -ClientExe "src\EasyRDP.Client.Wpf\bin\Release\net8.0-windows\EasyRDP.Client.Wpf.exe" `
#         -ServerExe "src\EasyRDP.Server.Wpf\bin\Release\net40\EasyRDP.Server.Wpf.exe"
#
#   只抓某一个：
#     powershell -ExecutionPolicy Bypass -File tools\capture-screenshots.ps1 -Only client
#
#   截图默认输出到 docs\images\，文件名与 README 中引用的保持一致。

param(
    [string]$ClientExe = "src\EasyRDP.Client.Wpf\bin\Release\net8.0-windows\EasyRDP.Client.Wpf.exe",
    [string]$ServerExe = "src\EasyRDP.Server.Wpf\bin\Release\net40\EasyRDP.Server.Wpf.exe",
    [string]$OutDir    = "docs\images",
    [ValidateSet("all", "client", "server")]
    [string]$Only      = "all",
    [int]$WaitSeconds  = 6
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$out  = Join-Path $root $OutDir
New-Item -ItemType Directory -Force -Path $out | Out-Null

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
[void][Win32]::SetProcessDPIAware()

function Save-WindowShot {
    param([System.Diagnostics.Process]$Proc, [string]$Name)

    $Proc.Refresh()
    if ($Proc.MainWindowHandle -eq [IntPtr]::Zero) {
        Write-Warning "$Name 未找到窗口，跳过"
        return
    }
    [void][Win32]::SetForegroundWindow($Proc.MainWindowHandle)
    Start-Sleep -Milliseconds 800

    $rect = New-Object Win32+RECT
    [void][Win32]::GetWindowRect($Proc.MainWindowHandle, [ref]$rect)
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    if ($w -le 0 -or $h -le 0) { Write-Warning "$Name 窗口尺寸异常，跳过"; return }

    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    $gfx.CopyFromScreen($rect.Left, $rect.Top, 0, 0, $bmp.Size)
    $path = Join-Path $out "$Name.png"
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $gfx.Dispose(); $bmp.Dispose()
    Write-Host "已保存 $path ($w x $h)"
}

$started = @()

if ($Only -ne "server") {
    $exe = Join-Path $root $ClientExe
    if (Test-Path $exe) {
        $started += Start-Process -FilePath $exe -PassThru
        Start-Sleep -Seconds $WaitSeconds
        Save-WindowShot -Proc $started[-1] -Name "client-browse"
    } else { Write-Warning "找不到客户端：$exe" }
}

if ($Only -ne "client") {
    $exe = Join-Path $root $ServerExe
    if (Test-Path $exe) {
        $started += Start-Process -FilePath $exe -PassThru
        Start-Sleep -Seconds $WaitSeconds
        Save-WindowShot -Proc $started[-1] -Name "server-main"
    } else { Write-Warning "找不到服务端：$exe" }
}

Write-Host ""
Write-Host "提示：连接后按 F11 进入全屏，再抓一张会话画面另存为 client-session.png。"
Write-Host "抓完后请手动关闭程序：$($started.Count) 个进程已启动。"
