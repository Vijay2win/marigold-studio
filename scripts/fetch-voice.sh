#!/bin/bash
# Fetch the packaged Kokoro neural voice model (~105 MB) into
# MarigoldStudio/Kokoro/ so it is bundled into the app.
# Model: kokoro-int8-en-v0_19 (Apache-2.0) via sherpa-onnx releases.
# The model files are gitignored; this script is the source of truth.
set -eu
cd "$(dirname "$0")/.."

DEST="MarigoldStudio/Kokoro"
if [ -f "$DEST/model.int8.onnx" ] && [ -f "$DEST/voices.bin" ] \
   && [ -f "$DEST/tokens.txt" ] && [ -f "$DEST/lexicon-en-us.txt" ] \
   && [ -d "$DEST/espeak-ng-data" ]; then
  echo "Kokoro voice already present in $DEST."
  exit 0
fi

mkdir -p "$DEST"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Kokoro voice model (~105 MB)..."
curl -fSL -o "$TMP/kokoro.tar.bz2" \
  https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-int8-en-v0_19.tar.bz2
tar xjf "$TMP/kokoro.tar.bz2" -C "$TMP" \
  kokoro-int8-en-v0_19/model.int8.onnx \
  kokoro-int8-en-v0_19/voices.bin \
  kokoro-int8-en-v0_19/tokens.txt \
  kokoro-int8-en-v0_19/LICENSE \
  kokoro-int8-en-v0_19/espeak-ng-data
cp "$TMP/kokoro-int8-en-v0_19/model.int8.onnx" "$DEST/"
cp "$TMP/kokoro-int8-en-v0_19/voices.bin" "$DEST/"
cp "$TMP/kokoro-int8-en-v0_19/tokens.txt" "$DEST/"
cp "$TMP/kokoro-int8-en-v0_19/LICENSE" "$DEST/KOKORO-LICENSE.txt"
rm -rf "$DEST/espeak-ng-data"
cp -R "$TMP/kokoro-int8-en-v0_19/espeak-ng-data" "$DEST/"

echo "Downloading pronunciation lexicon..."
curl -fSL -o "$DEST/lexicon-en-us.txt" \
  https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-en-us.txt

echo "Kokoro voice ready in $DEST:"
ls -lh "$DEST"
