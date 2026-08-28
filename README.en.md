# Pure File Clipboard

[简体中文](README.md)

A macOS Finder Quick Action that rewrites selected files as pure `public.file-url` pasteboard items, removing the plain-text filename representation that some receiving apps prefer by mistake.

> Status: experimental. The pasteboard output is verified, but receiving behavior varies between iOS apps. Test reports and issues are welcome.

This helps when copying files in Finder and pasting them through Universal Clipboard results in filenames instead of real attachments, or when only the second and later files in a multi-file selection arrive as attachments.

## How it works

Finder may put both a file URL and plain text on the first pasteboard item. Receiving apps choose which representation to load. Pure File Clipboard clears the general pasteboard and writes one `public.file-url`-only item per selected file.

It does not copy, move, upload, or modify the source files, and it does not run in the background.

## Install

Requirements: macOS and Xcode Command Line Tools. The installer compiles the small Swift helper locally.

```bash
git clone https://github.com/KingInUS/pure-file-clipboard.git
cd pure-file-clipboard
./install.sh
```

## Use

1. Select one or more files in Finder.
2. Right-click and choose **Quick Actions → 复制为纯文件对象**.
3. Paste in an app on a nearby iPhone or iPad signed in to the same Apple Account.

If the action is hidden, enable it under **System Settings → Keyboard → Keyboard Shortcuts → Services**.

## Uninstall

```bash
./uninstall.sh
```

The workflow is moved to the Trash so the operation is recoverable.

## Limitations

- The receiving app still decides whether it supports file URL pasteboard items.
- Source files must remain available until the paste completes.
- Cloud-only placeholders should be downloaded to the Mac first.
- Universal Clipboard requires nearby devices with Wi-Fi, Bluetooth, and Handoff enabled.
- The receiving device and app may use temporary storage or caches.

## Privacy

There is no network code, telemetry, analytics, or background process. The helper only receives the file paths explicitly selected in Finder.

## License

[MIT](LICENSE)

This project is not affiliated with or endorsed by Apple, Tencent, or WeChat.
