#!/bin/bash
# Marigold Studio: pull the latest code and regenerate the Xcode
# project, keeping the signing team you picked in Xcode.
#
# Why this exists: the .xcodeproj is generated from project.yml, so
# new source files only appear after `xcodegen generate` -- but that
# also wipes the Personal Team set in Xcode, and the next build
# fails with "requires a development team". This script saves the
# team ID before regenerating and puts it back afterwards.
#
# Usage: ./scripts/update.sh
set -u
cd "$(dirname "$0")/.." || exit 1

PBXPROJ="MarigoldStudio.xcodeproj/project.pbxproj"

# 1. Remember the signing team from the current generated project.
team=""
if [ -f "$PBXPROJ" ]; then
  team="$(grep -m1 -E 'DEVELOPMENT_TEAM = [A-Za-z0-9]+;' "$PBXPROJ" \
          | sed -E 's/.*DEVELOPMENT_TEAM = ([A-Za-z0-9]+);.*/\1/')"
fi

# 2. Pull the latest code (fast-forward only; never merge surprises).
echo "Pulling latest code..."
if ! git pull --ff-only; then
  echo "!! git pull failed. If you have local changes, commit or stash"
  echo "   them first, then run this script again."
  exit 1
fi

# 2b. Make sure the packaged Kokoro voice model is present.
./scripts/fetch-engine.sh || echo "!! Engine download failed."
./scripts/fetch-voice.sh || echo "!! Voice download failed; app will use the Apple voice."

# 3. Regenerate the project so new files are included.
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "!! XcodeGen not found. Install it with: brew install xcodegen"
  exit 1
fi
echo "Regenerating Xcode project..."
xcodegen generate || exit 1

# 4. Put the signing team back if regeneration dropped it.
if [ -n "$team" ] && [ -f "$PBXPROJ" ] \
   && ! grep -q "DEVELOPMENT_TEAM = $team;" "$PBXPROJ"; then
  tmp="$(mktemp)"
  awk -v team="$team" '
    { print }
    /CODE_SIGN_STYLE = Automatic;/ {
      match($0, /^[[:space:]]*/)
      indent = substr($0, RSTART, RLENGTH)
      print indent "DEVELOPMENT_TEAM = " team ";"
    }
  ' "$PBXPROJ" > "$tmp" && mv "$tmp" "$PBXPROJ"
  echo "Restored signing team $team."
elif [ -z "$team" ]; then
  echo "Note: no signing team found in the old project. In Xcode, pick"
  echo "your Personal Team under Signing & Capabilities (SETUP.md step 4)."
fi

echo "Done. In Xcode, accept the project reload prompt if it appears,"
echo "then press Cmd+R."
if [ "$(uname)" = "Darwin" ]; then
  open MarigoldStudio.xcodeproj
fi
