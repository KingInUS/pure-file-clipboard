import AppKit
import Foundation

private enum CopyError: Error, CustomStringConvertible {
    case noInput
    case writeFailed
    case unexpectedItemCount(expected: Int, actual: Int)
    case unexpectedTypes(item: Int, types: [String])

    var description: String {
        switch self {
        case .noInput:
            return "No files were provided."
        case .writeFailed:
            return "The system pasteboard rejected the file URLs."
        case let .unexpectedItemCount(expected, actual):
            return "Expected \(expected) pasteboard items, found \(actual)."
        case let .unexpectedTypes(item, types):
            return "Item \(item + 1) contains unexpected types: \(types.joined(separator: ", "))."
        }
    }
}

private func fileURL(from argument: String) -> NSURL {
    if argument.hasPrefix("file://"), let url = URL(string: argument), url.isFileURL {
        return url.standardizedFileURL as NSURL
    }
    return URL(fileURLWithPath: argument).standardizedFileURL as NSURL
}

private func writePureFileURLs(_ urls: [NSURL], to pasteboard: NSPasteboard) throws {
    guard !urls.isEmpty else { throw CopyError.noInput }

    pasteboard.clearContents()
    guard pasteboard.writeObjects(urls) else { throw CopyError.writeFailed }

    let items = pasteboard.pasteboardItems ?? []
    guard items.count == urls.count else {
        throw CopyError.unexpectedItemCount(expected: urls.count, actual: items.count)
    }

    for (index, item) in items.enumerated() {
        let types = item.types.map(\.rawValue)
        guard types == [NSPasteboard.PasteboardType.fileURL.rawValue] else {
            throw CopyError.unexpectedTypes(item: index, types: types)
        }
    }
}

let arguments = Array(CommandLine.arguments.dropFirst())
let isSelfTest = arguments.first == "--self-test"
let input = isSelfTest
    ? ["/tmp/pure-file-clipboard-test-a.zip", "/tmp/pure-file-clipboard-test-b.mp4"]
    : arguments
let urls = input.map(fileURL(from:))
let pasteboard = isSelfTest
    ? NSPasteboard(name: NSPasteboard.Name("io.github.kinginus.pure-file-clipboard.self-test"))
    : NSPasteboard.general

do {
    try writePureFileURLs(urls, to: pasteboard)
    print("Wrote \(urls.count) pure file URL item(s).")
} catch {
    fputs("Pure File Clipboard: \(error)\n", stderr)
    exit(1)
}
