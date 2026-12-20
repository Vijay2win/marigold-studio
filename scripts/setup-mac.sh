#!/bin/bash
# Marigold Studio one-shot Mac setup check.
# Verifies requirements, installs XcodeGen (if Homebrew is present),
# generates the Xcode project, and opens it. See SETUP.md for the
# full walkthrough including signing and iPad preparation.
set -u
cd "$(dirname "$0")/.." || exit 1

ok=1
say()  { printf '%s\n' "$*"; }
pass() { printf '  [ok] %s\n' "$*"; }
fail() { printf '  [!!] %s\n' "$*"; ok=0; }

say "Marigold Studio setup check"
say ""

# Mac chip
chip="$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo unknown)"
case "$chip" in
  *Apple*) pass "Apple silicon Mac ($chip)" ;;
  *) say "  [..] Intel Mac ($chip): the latest Xcode needs Apple silicon,"
     say "       but Xcode 16+ on this Mac can still build the app." ;;
esac

# macOS version (Xcode 27 needs Tahoe 26.6+; project needs Xcode 16+)
macos="$(sw_vers -productVersion 2>/dev/null || echo 0)"
major="${macos%%.*}"
if [ "$major" -ge 26 ] 2>/dev/null; then
  pass "macOS $macos"
else
  say "  [..] macOS $macos: the latest Xcode needs Tahoe 26.6+, but any"
  say "       Xcode 16+ works for this project (older Xcodes:"
  say "       developer.apple.com/download/all)."
fi

# Disk space (~15 GB)
free_gb="$(df -g / | awk 'NR==2 {print $4}')"
if [ "${free_gb:-0}" -ge 15 ] 2>/dev/null; then
  pass "${free_gb} GB free disk space"
else
  fail "Only ${free_gb:-?} GB free; Xcode wants about 15 GB"
fi

# Xcode
if [ -d /Applications/Xcode.app ]; then
  xcode_ver="$(xcodebuild -version 2>/dev/null | head -1)"
  xcode_major="$(printf '%s' "$xcode_ver" | sed -E 's/Xcode ([0-9]+).*/\1/')"
  if [ "${xcode_major:-0}" -ge 16 ] 2>/dev/null; then
    pass "Xcode installed: $xcode_ver"
  else
    fail "Xcode too old ($xcode_ver); this project needs Xcode 16 or newer."
  fi
else
  fail "Xcode not found. Install it free from the Mac App Store: https://apps.apple.com/app/xcode/id497799835"
fi

# Homebrew + XcodeGen
if command -v brew >/dev/null 2>&1; then
  pass "Homebrew installed"
  if command -v xcodegen >/dev/null 2>&1; then
    pass "XcodeGen installed: $(xcodegen --version)"
  else
    say "  Installing XcodeGen..."
    if brew install xcodegen; then
      pass "XcodeGen installed"
    else
      fail "brew install xcodegen failed; see the output above."
    fi
  fi
else
  fail "Homebrew not found. Install: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\" then: brew install xcodegen"
fi

say ""
if [ "$ok" -ne 1 ]; then
  say "Fix the [!!] items above, then run this script again. Full guide: SETUP.md"
  exit 1
fi

say "Generating Xcode project..."
xcodegen generate || exit 1
say "Opening MarigoldStudio.xcodeproj ..."
open MarigoldStudio.xcodeproj
say ""
say "Next (one time, see SETUP.md steps 4-6):"
say "  1. Xcode > Settings > Apple Accounts: sign in (free account is fine)"
say "  2. Target MarigoldStudio > Signing & Capabilities: pick your Personal Team"
say "  3. Plug in the iPad, tap Trust, enable Developer Mode"
say "  4. Select the iPad in Xcode's toolbar and press Cmd+R"
