# Pure File Clipboard / 纯文件剪贴板

[English](README.en.md)

一个 macOS 访达快速操作：把 Mac 文件的真实内容、原始文件名和文件 URL 一起写入系统剪贴板，让它们通过“通用剪贴板”直接粘贴到 iPhone 或 iPad App。

> 当前状态：实验性。单个 MP3 已在 iPhone“文件”和微信中完成端到端验证；不同文件格式、系统版本和接收 App 仍可能有差异。

它主要解决这些问题：

- 访达复制文件后，iPhone App 只能粘贴文件名；
- 单个视频或压缩包不能成为真正附件；
- 多选文件时，只有部分项目成为附件；
- 文件可以发送，但接收 App 把原文件名改成随机英文和数字。

## 原理

访达复制文件时，剪贴板项目可能同时包含文件 URL 和纯文字文件名。有些 App 会选错表示，只得到文字。另一方面，单独的 Mac 文件 URL 也无法让 iPhone 读取 Mac 磁盘上的真实内容。

本工具为每个文件按顺序写入：

```text
文件自身的内容类型（例如 public.mp3 或 public.zip-archive）
com.apple.pasteboard.promised-suggested-file-name
public.url-name
public.file-url
```

- 第一项携带真实文件内容，使另一台设备能够收到附件；
- `com.apple.pasteboard.promised-suggested-file-name` 与 `public.url-name` 保留原文件名，同时不会被识别成普通文字；
- `public.file-url` 保留 Mac 本机的文件引用；
- 不写入 `public.utf8-plain-text` 等纯文字表示。

工具不会移动、修改或上传原文件，也不常驻后台。文件内容会暂时进入系统剪贴板内存；直接粘贴到微信时，不需要先在 iPhone“文件”App 中保存一份。

## 安装

要求：macOS，以及可用的 Xcode Command Line Tools。安装脚本会在本机编译一个小型 Swift 辅助程序。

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

首次读取“下载”“文稿”或“桌面”中的文件时，macOS 可能询问是否允许访问。选择“允许”后，同一版本通常不会再次询问。由于安装脚本在本地编译和签名，重新安装或更新程序后，macOS 可能要求重新授权。

## 卸载

```bash
./uninstall.sh
```

工作流会被移动到废纸篓，方便恢复。

## 限制

- 不再限制单次选择的总文件大小；批量复制大视频时会暂时占用系统剪贴板内存，通用剪贴板跨设备同步耗时取决于实际体积。
- 目前只支持普通文件，不支持文件夹。
- 接收 App 最终仍然决定支持哪些剪贴板类型。
- 仅位于云端的占位文件应先下载到 Mac。
- 通用剪贴板要求设备靠近，并开启 Wi-Fi、蓝牙和“接力”。
- 接收设备和目标 App 仍可能使用临时空间或缓存；微信保存已发送附件所占的空间无法省略。

## 隐私与安全

- 无网络代码；
- 无遥测、分析或后台进程；
- 只在用户主动运行快速操作时读取明确选中的文件；
- `--self-test` 使用独立命名剪贴板，不覆盖系统通用剪贴板。

## 开发

```bash
mkdir -p build
xcrun swiftc -O \
  -framework AppKit \
  -framework UniformTypeIdentifiers \
  Sources/CopyPureFile.swift \
  -o build/copy-pure-file
build/copy-pure-file --self-test
```

## 许可证

[MIT](LICENSE)

本项目与 Apple、腾讯或微信不存在隶属或背书关系。
