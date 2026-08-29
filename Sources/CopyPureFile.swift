import AppKit
import Foundation
import UniformTypeIdentifiers

private let maximumTotalBytes = 50 * 1024 * 1024
private let urlNameType = NSPasteboard.PasteboardType("public.url-name")

private enum CopyError: Error, CustomStringConvertible {
    case noInput
    case notARegularFile(String)
    case tooLarge(actual: Int, maximum: Int)
    case cannotSetData(String)
    case cannotSetName(String)
    case cannotSetURL(String)
    case writeFailed
    case unexpectedItemCount(expected: Int, actual: Int)
    case unexpectedTypes(item: Int, types: [String])
    case unexpectedName(item: Int, expected: String, actual: String?)

    var description: String {
        switch self {
        case .noInput:
            return "No files were provided."
        case let .notARegularFile(path):
            return "Only regular files are currently supported: \(path)"
        case let .tooLarge(actual, maximum):
            let formatter = ByteCountFormatter()
            formatter.countStyle = .file
            return "The selection is \(formatter.string(fromByteCount: Int64(actual))); the current limit is \(formatter.string(fromByteCount: Int64(maximum)))."
        case let .cannotSetData(path):
            return "Could not put the file contents on the pasteboard: \(path)"
        case let .cannotSetName(path):
            return "Could not put the filename on the pasteboard: \(path)"
        case let .cannotSetURL(path):
            return "Could not put the file URL on the pasteboard: \(path)"
        case .writeFailed:
            return "The system pasteboard rejected the file items."
        case let .unexpectedItemCount(expected, actual):
            return "Expected \(expected) pasteboard items, found \(actual)."
        case let .unexpectedTypes(item, types):
            return "Item \(item + 1) contains unexpected types: \(types.joined(separator: ", "))."
        case let .unexpectedName(item, expected, actual):
            return "Item \(item + 1) has filename \(actual ?? "nil"); expected \(expected)."
        }
    }
}

private func fileURL(from argument: String) -> URL {
    if argument.hasPrefix("file://"), let url = URL(string: argument), url.isFileURL {
        return url.standardizedFileURL
    }
    return URL(fileURLWithPath: argument).standardizedFileURL
}

private func contentType(for url: URL) throws -> UTType {
    let values = try url.resourceValues(forKeys: [.isRegularFileKey, .contentTypeKey])
    guard values.isRegularFile == true else {
        throw CopyError.notARegularFile(url.path)
    }
    return values.contentType
        ?? UTType(filenameExtension: url.pathExtension)
        ?? .data
}

private func makePasteboardItem(for url: URL) throws -> NSPasteboardItem {
    let type = try contentType(for: url)
    let data = try Data(contentsOf: url, options: [.mappedIfSafe])
    let item = NSPasteboardItem()

    // Fidelity order matters: prefer the actual bytes, then their display name,
    // and retain the Mac file URL as a final representation.
    guard item.setData(data, forType: NSPasteboard.PasteboardType(type.identifier)) else {
        throw CopyError.cannotSetData(url.path)
    }
    guard item.setString(url.lastPathComponent, forType: urlNameType) else {
        throw CopyError.cannotSetName(url.path)
    }
    guard item.setString(url.absoluteString, forType: .fileURL) else {
        throw CopyError.cannotSetURL(url.path)
    }
    return item
}

private func validate(_ pasteboard: NSPasteboard, urls: [URL]) throws {
    let items = pasteboard.pasteboardItems ?? []
    guard items.count == urls.count else {
        throw CopyError.unexpectedItemCount(expected: urls.count, actual: items.count)
    }

    for (index, pair) in zip(items, urls).enumerated() {
        let (item, url) = pair
        let expectedContentType = try contentType(for: url).identifier
        let types = item.types.map(\.rawValue)
        let expectedTypes = [
            expectedContentType,
            urlNameType.rawValue,
            NSPasteboard.PasteboardType.fileURL.rawValue,
        ]
        guard types == expectedTypes else {
            throw CopyError.unexpectedTypes(item: index, types: types)
        }
        let actualName = item.string(forType: urlNameType)
        guard actualName == url.lastPathComponent else {
            throw CopyError.unexpectedName(
                item: index,
                expected: url.lastPathComponent,
                actual: actualName
            )
        }
    }
}

private func writeFileItems(_ urls: [URL], to pasteboard: NSPasteboard) throws {
    guard !urls.isEmpty else { throw CopyError.noInput }

    let totalBytes = try urls.reduce(0) { partialResult, url in
        let values = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard values.isRegularFile == true else {
            throw CopyError.notARegularFile(url.path)
        }
        return partialResult + (values.fileSize ?? 0)
    }
    guard totalBytes <= maximumTotalBytes else {
        throw CopyError.tooLarge(actual: totalBytes, maximum: maximumTotalBytes)
    }

    let items = try urls.map(makePasteboardItem(for:))
    pasteboard.clearContents()
    guard pasteboard.writeObjects(items) else { throw CopyError.writeFailed }
    try validate(pasteboard, urls: urls)
}

private func runSelfTest() throws {
    let fileManager = FileManager.default
    let directory = fileManager.temporaryDirectory
        .appendingPathComponent("pure-file-clipboard-\(UUID().uuidString)", isDirectory: true)
    try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? fileManager.removeItem(at: directory) }

    let files: [(String, Data)] = [
        ("测试压缩包.zip", Data([0x50, 0x4b, 0x03, 0x04])),
        ("sample-video.mp4", Data([0x00, 0x00, 0x00, 0x18, 0x66, 0x74, 0x79, 0x70])),
    ]
    let urls = try files.map { name, data -> URL in
        let url = directory.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }
    let pasteboard = NSPasteboard(
        name: NSPasteboard.Name("io.github.kinginus.pure-file-clipboard.self-test")
    )
    try writeFileItems(urls, to: pasteboard)
}

let arguments = Array(CommandLine.arguments.dropFirst())

do {
    if arguments == ["--self-test"] {
        try runSelfTest()
        print("Self-test passed: content, filename, and file URL representations are valid.")
    } else {
        let urls = arguments.map(fileURL(from:))
        try writeFileItems(urls, to: .general)
        print("Wrote \(urls.count) complete file item(s).")
    }
} catch {
    fputs("Pure File Clipboard: \(error)\n", stderr)
    exit(1)
}
