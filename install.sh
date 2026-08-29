#!/bin/zsh
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
workflow_name='复制为纯文件对象.workflow'
services_dir="${HOME}/Library/Services"
target="${services_dir}/${workflow_name}"
source_workflow="${repo_dir}/Workflow/${workflow_name}"
stage_dir="$(mktemp -d "${TMPDIR:-/tmp}/pure-file-clipboard.XXXXXX")"

cleanup() {
    rm -rf -- "$stage_dir"
}
trap cleanup EXIT

if [[ -e "$target" ]]; then
    current_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$target/Contents/Info.plist" 2>/dev/null || true)"
    if [[ "$current_id" != 'io.github.kinginus.pure-file-clipboard' && "$current_id" != 'com.codex.pure-file-clipboard' ]]; then
        print -u2 "Refusing to replace an unrelated workflow at: $target"
        exit 1
    fi
fi

staged_workflow="${stage_dir}/${workflow_name}"
/usr/bin/ditto "$source_workflow" "$staged_workflow"

helper="${staged_workflow}/Contents/Resources/copy-pure-file"
/usr/bin/xcrun swiftc -O -framework AppKit -framework UniformTypeIdentifiers "${repo_dir}/Sources/CopyPureFile.swift" -o "$helper"
/usr/bin/codesign --force --sign - "$helper" >/dev/null
"$helper" --self-test

/bin/mkdir -p "$services_dir"
/usr/bin/ditto "$staged_workflow" "$target"
/usr/bin/xattr -cr "$target"
/usr/bin/codesign --force --deep --sign - "$target" >/dev/null
/usr/bin/codesign --verify --deep --strict "$target"

/System/Library/CoreServices/pbs -read_bundle "$target" >/dev/null 2>&1 || true
/System/Library/CoreServices/pbs -update zh-Hans en >/dev/null 2>&1 || true

print "Installed: $target"
print 'Finder → right-click files → Quick Actions → 复制为纯文件对象'
