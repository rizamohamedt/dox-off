<div align="center">

<img src="ScreenVeil/AppIcon.iconset/icon_512x512@2x.png" alt="Dox Off icon: three black redaction lines on a light document" width="132" />

# Dox Off

**Share the window. Keep the secrets.**

A private, live view of a Mac window or display with sensitive text covered. Share that view in your call.

Built with SwiftUI, ScreenCaptureKit, and Vision. Runs on your Mac.

<a href="https://github.com/rizamohamedt/dox-off/releases/latest/download/Dox-Off.dmg"><img src="Docs/download-macos.svg" alt="Download Dox Off for macOS — latest DMG" width="570" /></a>

<sub>Free download · macOS 14 or newer · <a href="https://github.com/rizamohamedt/dox-off/releases/latest">Release notes</a></sub>

</div>

## Why it exists

I was on a Discord call with a prominent founder and a lot of other people. He shared his screen, opened an email, and his address appeared for everyone to see. It happened in a second. Dox Off started with a simple question: what if the window you shared could cover those details first?

## How it works

1. **Choose a window or an entire display** with macOS’s native sharing picker.
2. **Launch Safe View.** Dox Off captures that window, reads visible text on your Mac, and covers matches with black bars.
3. **Confirm the Safe View sharing offer** if macOS presents one for your call. Otherwise, stop your existing share and select the **Dox Off Safe View** window in your meeting app. Check the meeting preview before you go live.

The menu bar keeps the controls close when a call starts. Settings also offers launch at login.

### What can be covered

| Rule | Examples |
| --- | --- |
| Email addresses | Personal or work email addresses |
| Phone numbers and long IDs | Phone numbers, tracking codes, long identifiers |
| Addresses and unit numbers | Streets, residences, apartments, rooms |
| Money amounts | Prices and balances with common currency symbols |
| Your own words | Names or phrases you add locally |

The sample updates immediately as you change the rules. Live capture uses the rules selected when you launch Safe View.

## Privacy and limits

Dox Off processes frames locally. It does not upload or save captured frames. Your rules are stored in local macOS preferences.

OCR and text patterns can miss unusual formats, images, text that flashes briefly, or content that is too small to read. **Always check the meeting app’s outgoing preview.** Sharing the original window or your entire display bypasses Dox Off. A Safe View offer does not guarantee that a previous, unprotected share has ended. Dox Off cannot intercept or replace another app’s screen sharing selection without that app's cooperation.

The macOS system picker selects one source window or display. Dox Off waits for you to review the selection before capture begins. It does not repeatedly request app-wide Screen Recording access on launch. With display capture, keep Safe View on another monitor so it does not appear inside the captured display.

## Build and run

Requires macOS 14 or newer, Xcode, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

For a ready-to-install build, use the **Download for macOS** button above. Open the DMG and drag Dox Off to Applications. The app is currently unsigned, so macOS may require explicit first-open approval.

```sh
xcodegen generate
xcodebuild -project ScreenVeil.xcodeproj -scheme ScreenVeil \
  -configuration Release -derivedDataPath .build build
open '.build/Build/Products/Release/Dox Off.app'
```

To create a drag-to-Applications disk image after building:

```sh
python3 Packaging/make-art.py
./Packaging/build-dmg.sh
```

## Project map

| Path | Role |
| --- | --- |
| `ScreenVeil/CaptureController.swift` | macOS picker and ScreenCaptureKit stream lifecycle |
| `ScreenVeil/SourcePickerObserver.swift` | Native picker callbacks |
| `ScreenVeil/RedactingStreamOutput.swift` | Frame validation and OCR pipeline |
| `ScreenVeil/Redactor.swift` | Vision text recognition and black-bar rendering |
| `ScreenVeil/ContentView.swift` | Two-page app shell |
| `ScreenVeil/StudioView.swift` | Capture controls and live preview |
| `ScreenVeil/SettingsView.swift` | Redaction rules and login behavior |
| `ScreenVeil/OnboardingView.swift` | Two-step first-run setup |
| `ScreenVeil/DemoPreview.swift` | Live sample preview state |
| `ScreenVeil/DesignSystem.swift` | Native glass controls and typography |
| `ScreenVeil/ScreenVeilApp.swift` | Main window, Safe View, and menu bar controls |
| `Packaging/build-demo-screenshots.py` | Fictional browser-rendered demo screenshots |
| `Packaging/build-dmg.sh` | Local installer image |
| `Docs/ARCHITECTURE.md` | Capture pipeline and failure modes |
| `Makefile` | Repeatable build, redaction check, and packaging commands |

The sample inbox uses fictional details. The font is [Instrument Serif](https://fonts.google.com/specimen/Instrument+Serif), distributed under its included SIL Open Font License.
