#!/bin/bash
# Fetch sherpa-onnx + onnxruntime xcframeworks into the local
# Vendor/SherpaOnnx package, stripping onnxruntime's Headers so
# Xcode does not fail with "Multiple commands produce
# include/module.modulemap" (both frameworks ship one).
set -eu
cd "$(dirname "$0")/.."
DEST="Vendor/SherpaOnnx/Frameworks"
if [ -d "$DEST/sherpa-onnx.xcframework" ] && [ -d "$DEST/onnxruntime.xcframework" ] \
   && [ -d "$DEST/onnxruntime.xcframework/ios-arm64/Headers" ]; then
  echo "Speech engine already present."
  exit 0
fi
mkdir -p "$DEST"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "Downloading speech engine (~95 MB)..."
curl -fSL -o "$TMP/sherpa.zip" \
  https://github.com/willwade/sherpa-onnx-spm/releases/download/1.13.8/sherpa-onnx.xcframework.zip
curl -fSL -o "$TMP/ort.zip" \
  https://github.com/willwade/sherpa-onnx-spm/releases/download/1.13.8/onnxruntime.xcframework.zip
unzip -q "$TMP/sherpa.zip" -d "$TMP/sherpa"
unzip -q "$TMP/ort.zip" -d "$TMP/ort"
rm -rf "$DEST/sherpa-onnx.xcframework" "$DEST/onnxruntime.xcframework"
cp -R "$TMP/sherpa/sherpa-onnx.xcframework" "$DEST/"
cp -R "$TMP/ort/onnxruntime/onnxruntime.xcframework" "$DEST/"
# Remove only onnxruntime's module.modulemap (never imported; it
# collides with sherpa-onnx's). Headers dirs must stay: the
# xcframework Info.plist declares HeadersPath for each slice.
find "$DEST/onnxruntime.xcframework" -name module.modulemap -delete
echo "Speech engine ready."
