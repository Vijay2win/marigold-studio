#!/bin/bash
# Fetch sherpa-onnx + onnxruntime xcframeworks into the local
# Vendor/SherpaOnnx package.
# sherpa-onnx 1.13.8 requires onnxruntime API 28 (ORT 1.28.2);
# the onnxruntime zip in the sherpa-onnx-spm release is older
# (1.24) and fails at runtime, so ORT comes from the sherpa
# maintainer's onnxruntime-libs release instead. Its framework
# layout also avoids the include/module.modulemap collision.
set -eu
cd "$(dirname "$0")/.."
DEST="Vendor/SherpaOnnx/Frameworks"
if [ -d "$DEST/sherpa-onnx.xcframework" ] \
   && [ -d "$DEST/onnxruntime.xcframework/ios-arm64/onnxruntime.framework" ]; then
  echo "Speech engine already present."
  exit 0
fi
mkdir -p "$DEST"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "Downloading speech engine (~65 MB)..."
curl -fSL -o "$TMP/sherpa.zip" \
  https://github.com/willwade/sherpa-onnx-spm/releases/download/1.13.8/sherpa-onnx.xcframework.zip
curl -fSL -o "$TMP/ort.zip" \
  https://github.com/csukuangfj/onnxruntime-libs/releases/download/v1.28.2/onnxruntime-ios-static-xcframework-1.28.2.xcframework.zip
unzip -q "$TMP/sherpa.zip" -d "$TMP/sherpa"
unzip -q "$TMP/ort.zip" -d "$TMP/ort"
rm -rf "$DEST/sherpa-onnx.xcframework" "$DEST/onnxruntime.xcframework"
cp -R "$TMP/sherpa/sherpa-onnx.xcframework" "$DEST/"
cp -R "$TMP/ort/onnxruntime.xcframework" "$DEST/"
echo "Speech engine ready."
