#!/bin/zsh
set -euo pipefail

workflow_name='复制为纯文件对象.workflow'
target="${HOME}/Library/Services/${workflow_name}"

if [[ ! -e "$target" ]]; then
    print 'Pure File Clipboard is not installed.'
    exit 0
fi

current_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$target/Contents/Info.plist" 2>/dev/null || true)"
if [[ "$current_id" != 'io.github.kinginus.pure-file-clipboard' && "$current_id" != 'com.codex.pure-file-clipboard' ]]; then
    print -u2 "Refusing to move an unrelated workflow: $target"
    exit 1
fi

trash_dir="${HOME}/.Trash"
trash_name="复制为纯文件对象-$(date '+%Y%m%d-%H%M%S')-$$.workflow"
/bin/mkdir -p "$trash_dir"
/bin/mv -- "$target" "${trash_dir}/${trash_name}"
/System/Library/CoreServices/pbs -update zh-Hans en >/dev/null 2>&1 || true

print "Moved to Trash: ${trash_dir}/${trash_name}"
