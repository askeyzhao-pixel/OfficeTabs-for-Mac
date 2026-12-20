#!/bin/bash
# 重新编译并安装 OfficeTabs：在终端运行  bash ~/Projects/OfficeTabs/build.sh
set -euo pipefail
cd "$(dirname "$0")"
APP=/Applications/OfficeTabs.app
mkdir -p build
# 按本机架构编译（Apple Silicon 为 arm64，Intel 为 x86_64）
ARCH="$(uname -m)"
swiftc -O -swift-version 5 -target "${ARCH}-apple-macosx13.0" \
  -framework Cocoa -framework ApplicationServices -framework ServiceManagement \
  Sources/*.swift -o build/OfficeTabs
if [ "${1:-}" = "--compile-only" ]; then echo "compiled: $(pwd)/build/OfficeTabs"; exit 0; fi
pkill -x OfficeTabs 2>/dev/null || true
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp build/OfficeTabs "$APP/Contents/MacOS/OfficeTabs"
cp Info.plist "$APP/Contents/Info.plist"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"
echo "installed: $APP"
