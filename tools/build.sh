#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
sdk="$(cd "${1:?provide the ps3recomp checkout}" && pwd)"
cd "$root"
build="$root/build"
python3 tools/lift.py "$sdk" "$build/generated"
cxx=(-std=gnu++17 -O2 "-I$build/generated" "-I$sdk/runtime/ppu" -x c++)
files=("$build/generated/ppu_recomp.c" Sources/Probe.cpp)
c++ "${cxx[@]}" -DPROBE_CLI "${files[@]}" -o "$build/host-check"
"$build/host-check"
if [[ "${2:-}" == "--host-only" ]]; then exit 0; fi
app="$build/Payload/AsuraProbe.app"
mkdir -p "$app"
ios=(-isysroot "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios17.0)
xcrun --sdk iphoneos clang++ "${ios[@]}" "${cxx[@]}" -c "${files[0]}" -o "$build/lift.o"
xcrun --sdk iphoneos clang++ "${ios[@]}" "${cxx[@]}" -c "${files[1]}" -o "$build/probe.o"
xcrun --sdk iphoneos clang "${ios[@]}" -fobjc-arc -fblocks -Os -c Sources/App.m -o "$build/app.o"
xcrun --sdk iphoneos clang++ "${ios[@]}" "$build/app.o" "$build/probe.o" "$build/lift.o" \
  -framework CoreGraphics -framework UIKit -framework Foundation -framework QuartzCore -framework MetalKit -framework Metal -o "$app/AsuraProbe"
cp Sources/Info.plist "$app/Info.plist"
cp "$sdk/LICENSE" "$app/ps3recomp-LICENSE.txt"
plutil -lint "$app/Info.plist"
xcrun lipo "$app/AsuraProbe" -verify_arch arm64
(cd "$build" && /usr/bin/zip -q -r -FS AsuraProbe-unsigned.ipa Payload)
unzip -tq "$build/AsuraProbe-unsigned.ipa"
