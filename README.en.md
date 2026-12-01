# Pure File Clipboard

[简体中文](README.md)

A macOS Finder Quick Action that puts a file's real contents, original filename, and file URL on the system pasteboard so it can be pasted directly into an iPhone or iPad app through Universal Clipboard.

> Status: experimental. A single MP3 has been verified end to end with the iPhone Files app and WeChat. Other formats, OS releases, and receiving apps may behave differently.

It addresses cases where Universal Clipboard produces only a filename, fails to attach a single video or archive, drops items from a multi-file selection, or replaces the original attachment name with a random identifier.

## How it works

Finder may put both a file URL and plain-text filename representations on the pasteboard. Some apps choose the text representation. A Mac-only file URL is also insufficient by itself because an iPhone cannot access the Mac's filesystem.

Pure File Clipboard writes four representations for every selected file, in fidelity order:

```text
The file's own content type, such as public.mp3 or public.zip-archive
com.apple.pasteboard.promised-suggested-file-name
public.url-name
public.file-url
```

The first representation carries the real bytes across devices. `com.apple.pasteboard.promised-suggested-file-name` and `public.url-name` preserve the original filename without behaving like plain text, and `public.file-url` retains the local Mac reference. Plain-text pasteboard types are intentionally omitted.

The tool does not move, modify, or upload the source file, and it has no background process. File bytes temporarily occupy pasteboard memory. Pasting directly into WeChat does not require saving an intermediate copy in the iPhone Files app.

## Install

Requirements: macOS and Xcode Command Line Tools. The installer compiles a small Swift helper locally.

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

The first read from Downloads, Documents, or Desktop may trigger a macOS Files and Folders permission prompt. Once allowed, the same build should not ask again. Because the installer builds and signs the helper locally, reinstalling or updating it may require authorization again.

## Uninstall

```bash
./uninstall.sh
```

The workflow is moved to the Trash so the operation is recoverable.

## Limitations

- There is no enforced total selection size limit; copying large video batches temporarily occupies system pasteboard memory and may take longer to sync over Universal Clipboard.
- Only regular files are supported; folders are not.
- Receiving apps still decide which pasteboard types they accept.
- Cloud-only placeholders should be downloaded to the Mac first.
- Universal Clipboard requires nearby devices with Wi-Fi, Bluetooth, and Handoff enabled.
- The receiving device and app may use temporary storage or caches. Storage used by a sent WeChat attachment is unavoidable.

## Privacy

There is no network code, telemetry, analytics, or background process. The helper only reads files explicitly selected by the user. `--self-test` uses a separate named pasteboard and does not replace the general pasteboard.

## Development

```bash
mkdir -p build
xcrun swiftc -O \
  -framework AppKit \
  -framework UniformTypeIdentifiers \
  Sources/CopyPureFile.swift \
  -o build/copy-pure-file
build/copy-pure-file --self-test
```

## License

[MIT](LICENSE)

This project is not affiliated with or endorsed by Apple, Tencent, or WeChat.
