#!/bin/sh
# Build gpu-capture for the iPhone 8 / 8 Plus (A11, AGXG10P) on iOS 16, ad-hoc (ldid)
# signed; no developer certificate. Needs macOS with Xcode and ldid: run it on a Mac or on
# a CI macOS runner (.github/workflows/a11-ios-capture.yml). Output: build/gpu-capture and
# build/SHA256SUMS. The sources and entitlements are the shared ones in ../../a10/ios-capture.
set -eu
cd "$(dirname "$0")"
command -v ldid >/dev/null || { echo 'ldid is required (brew install ldid).' >&2; exit 1; }
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
SHARED=../../a10/ios-capture
mkdir -p build/inc/IOKit
# The iOS SDK has no IOKit headers. iohook.m only needs the Mach types (it finds the IOKit
# functions with dlsym), so a stub header is enough.
printf '#include <mach/mach.h>\n' > build/inc/IOKit/IOKitLib.h
xcrun --sdk iphoneos clang -target arm64-apple-ios16.0 -isysroot "$SDK" -Os -fobjc-arc \
    -Ibuild/inc -framework Foundation -framework Metal "$SHARED/capture.m" -o build/gpu-capture
xcrun --sdk iphoneos strip -S build/gpu-capture
ldid -S"$SHARED/entitlements.plist" build/gpu-capture
( cd build && shasum -a 256 gpu-capture > SHA256SUMS && cat SHA256SUMS )
