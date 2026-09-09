#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p build/caffeina.app/Contents/MacOS
swiftc -parse-as-library -O -framework AppKit Sources/main.swift -o build/caffeina.app/Contents/MacOS/caffeina
cp Info.plist build/caffeina.app/Contents/Info.plist
codesign --force --sign - build/caffeina.app
codesign --verify --strict build/caffeina.app
