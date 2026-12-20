# Setup: from zero to Marigold Studio on the iPad

Everything needed to load this project in Xcode and deploy it to a
personal iPad. Total time: about 30–60 minutes, most of it the Xcode
download. Cost: $0 with a free Apple Account (see "The 7-day rule").

## Requirements checklist

| Need | Requirement | How to check |
| --- | --- | --- |
| Mac | Apple silicon (M1 or later) for current Xcode | Apple menu → About This Mac → Chip |
| macOS | Tahoe 26.6 or later for Xcode 27 (older macOS: see below) | About This Mac → macOS |
| Disk space | ~15 GB free (Xcode ~3.2 GB download, more once installed) | About This Mac → Storage |
| Xcode | Latest from the Mac App Store (27.3 as of Dec 2026) | App Store → search "Xcode" |
| Apple Account | Any free Apple Account (no paid program needed) | The one used on the iPad is fine |
| iPad | iPadOS 17 or later | iPad Settings → General → About |
| Cable | USB-C (or Lightning) cable Mac ↔ iPad, first time only | — |
| Homebrew + XcodeGen | Generates the Xcode project from `project.yml` | `brew --version`, `xcodegen --version` |

If the Mac is on an older macOS and cannot update: Xcode 26.3 is the
last release for macOS Sequoia 15.6, and older Xcodes are at
<https://developer.apple.com/download/all>. This project needs
Xcode 16 or newer, so any of those work.

## Step 1 — Install Xcode

1. Open the **App Store** on the Mac, search **Xcode**, click **Get**.
   Direct link: <https://apps.apple.com/app/xcode/id497799835>
2. When it finishes, open Xcode once and accept the license. Let it
   install any components it asks for (iOS platform support).
3. In Terminal, point the command-line tools at it and verify:

   ```sh
   sudo xcode-select -s /Applications/Xcode.app
   xcodebuild -version
   ```

## Step 2 — Install Homebrew and XcodeGen

Skip anything already installed (`brew --version` to check).

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install xcodegen
```

Or, from the repo root, `brew bundle` installs everything in the
`Brewfile` (currently just XcodeGen).

## Step 3 — Get the code and generate the project

```sh
git clone https://github.com/Vijay2win/marigold-studio.git
cd marigold-studio
xcodegen generate
open MarigoldStudio.xcodeproj
```

`scripts/setup-mac.sh` does steps 2–3 checks for you: it verifies the
Mac, macOS, Xcode, and disk space, installs XcodeGen if Homebrew is
present, generates the project, and opens it.

## Step 4 — Sign in and set signing (one time)

1. Xcode → **Settings → Apple Accounts** (older Xcode: Accounts) →
   **+** → sign in with the Apple Account. A free account appears as a
   **Personal Team**.
2. In the project navigator, select the **MarigoldStudio** project →
   **MarigoldStudio** target → **Signing & Capabilities**:
   - **Automatically manage signing**: on.
   - **Team**: your Personal Team.
   - Bundle Identifier stays `com.marigoldstudio.app`. If Xcode says
     it is taken, append a suffix, e.g. `com.marigoldstudio.app.family`.

> **Regenerating resets signing.** The Xcode project is generated from
> `project.yml`, so re-running `./scripts/setup-mac.sh` or
> `xcodegen generate` wipes the Team (and any bundle-ID suffix) you set
> in Xcode, and the "requires a development team" error returns.
> Either just re-pick the team (10 seconds), or make it permanent:
> add `DEVELOPMENT_TEAM: YOURTEAMID` under `settings: base:` in
> `project.yml` (find the ID in Xcode → Settings → Apple Accounts →
> your team), then regenerate once.

## Step 5 — Prepare the iPad (one time)

1. Connect the iPad to the Mac with the cable, unlock it, and tap
   **Trust** on "Trust This Computer", entering the iPad passcode.
2. Turn on **Developer Mode**: iPad **Settings → Privacy & Security →
   Developer Mode** → on → Restart → after reboot, **Turn On** and
   enter the passcode. (If the Developer Mode row is missing, keep the
   iPad plugged in and open Xcode → Window → Devices and Simulators;
   the row appears after pairing.)

## Step 6 — Run it on the iPad

1. In Xcode's toolbar, choose the iPad as the run destination (the
   device menu next to the scheme name). If it says "Preparing" or
   downloads symbols, let it finish.
2. Press **⌘R** (Run). First build takes a few minutes.
3. If the iPad shows **"Untrusted Developer"**: iPad **Settings →
   General → VPN & Device Management** → your Apple Account under
   Developer App → **Trust**. Then launch Marigold Studio from the
   home screen.

Optional but recommended: **⌘U** runs the unit tests (crossword grids,
math generation, content volume) before the first deploy.

After the first cable deploy, later runs can go over Wi-Fi: Xcode →
Window → Devices and Simulators → select the iPad → **Connect via
network**.

## Get a natural reading voice (recommended, one time)

The app automatically uses the best English voice installed on the
iPad. The built-in compact voice sounds robotic; Apple's free
**Premium** voices sound like a person reading. Apps cannot download
voices, so do this once in iPad Settings:

1. **Settings → Accessibility → Spoken Content** (older iPadOS:
   Read & Speak) → **Voices → English**.
2. Download **Ava (Premium)** or **Zoe (Premium)** (100–400 MB, use
   Wi-Fi). Samantha (Enhanced) is the fallback if Premium is absent.
3. Open Marigold Studio. It detects the new voice by itself; the home
   screen shows "Voice: Ava (Premium)". If only the compact voice is
   installed, the home screen shows a "Get a nicer voice" button with
   these steps.

Note: Siri's own voices are reserved for Apple's apps and cannot be
used by third-party apps; Premium Ava/Zoe are the most natural voices
an app can use.

## The 7-day rule (free account)

Apps signed with a free Personal Team expire after **7 days** and stop
launching. Nothing is lost: plug in (or use Wi-Fi), press **⌘R** again,
and the app is re-signed for another week. Saved paintings, sentences,
and stars stay on the iPad.

Ways to avoid the weekly re-run:

- **Apple Developer Program ($99/year)**: profiles last a year, plus
  TestFlight (installs last 90 days and update over the air). This is
  the comfortable option for a family app that should just always work.
- A weekly calendar reminder to press ⌘R takes 2 minutes and is free.

## Updating later

```sh
cd marigold-studio
./scripts/update.sh
```

That pulls the latest code, regenerates the project (so newly added
source files appear in Xcode), and restores the signing team you
picked in Xcode — plain `xcodegen generate` wipes it, and the next
build then fails with "requires a development team". Then accept
Xcode's project-reload prompt if it appears and press ⌘R. The
generated `.xcodeproj` is gitignored; never edit it by hand — change
`project.yml` and regenerate.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| "Signing for MarigoldStudio requires a development team" | Step 4: pick the Personal Team |
| "Failed to register bundle identifier" | Append a suffix to the bundle ID (Step 4) |
| iPad not in Xcode's device menu | Unlock iPad, re-plug cable, tap Trust, check Developer Mode (Step 5) |
| "Untrusted Developer" on launch | Trust the certificate (Step 6.3) |
| App stopped launching after a week | 7-day rule: press ⌘R again |
| Xcode says iPadOS version too new/old | Update Xcode from the App Store, or update iPadOS |
| "Cannot find type … in scope" after pulling | New files are not in the generated project yet: run `./scripts/update.sh`, then ⌘R |
| Build errors after pulling | `./scripts/update.sh` again, then Product → Clean Build Folder (⇧⌘K) |
