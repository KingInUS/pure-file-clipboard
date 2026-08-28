# Pure File Clipboard / 纯文件剪贴板

[English](README.en.md)

一个 macOS 访达快速操作：将选中的文件作为纯 `public.file-url` 项目写入系统剪贴板，移除容易被接收 App 误选的纯文字文件名表示。

> 当前状态：实验性。剪贴板类型输出已经过验证，但不同 iOS App 的实际接收行为可能不同，欢迎提交测试结果和 Issue。

它主要用于解决这类问题：在 Mac 访达复制文件，再通过“通用剪贴板”粘贴到 iPhone App 时，App 只粘贴文件名，或者复制多个文件时只有第二个及后续文件成为真正附件。

## 原理

访达复制文件时，剪贴板项目可能同时包含：

```text
public.file-url
public.utf16-external-plain-text
public.utf8-plain-text
```

接收 App 可以自行选择读取哪种表示。有些 App 会优先读取文字，于是只能得到文件名。

本工具把每个选中文件重新写为：

```text
public.file-url
```

它不复制、移动或上传原文件，也不常驻后台。

## 安装

要求：macOS，以及可用的 Xcode Command Line Tools（安装脚本使用系统 Swift 编译器构建本地辅助程序）。

```bash
git clone https://github.com/KingInUS/pure-file-clipboard.git
cd pure-file-clipboard
./install.sh
```

安装位置：

```text
~/Library/Services/复制为纯文件对象.workflow
```

## 使用

1. 在访达选中一个或多个文件。
2. 右键选择“快速操作”→“复制为纯文件对象”。
3. 在附近、登录同一 Apple 账户的 iPhone 或 iPad App 中粘贴。

如果快速操作没有显示，请在“系统设置”→“键盘”→“键盘快捷键”→“服务”中启用它。

## 卸载

```bash
./uninstall.sh
```

工作流会被移动到废纸篓，方便恢复。

## 限制

- 接收 App 最终仍然决定是否接受文件 URL；本工具无法为不支持文件粘贴的 App 增加该能力。
- 原文件必须保持可访问，直到另一台设备完成粘贴。
- 仅位于云端的占位文件应先下载到 Mac。
- 通用剪贴板要求设备靠近，并开启 Wi-Fi、蓝牙和“接力”。
- 接收设备和目标 App 可能使用临时空间或缓存。

## 隐私与安全

- 无网络代码。
- 无遥测、分析或后台进程。
- 仅在用户主动运行快速操作时读取访达传入的文件路径。
- `--self-test` 使用独立命名剪贴板，不覆盖系统通用剪贴板。

## 开发

```bash
mkdir -p build
xcrun swiftc -O -framework AppKit Sources/CopyPureFile.swift -o build/copy-pure-file
build/copy-pure-file --self-test
```

## 许可证

[MIT](LICENSE)

本项目与 Apple、腾讯或微信不存在隶属或背书关系。
