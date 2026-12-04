# Reading Speed · Clínica de Dislexia

A Flutter app for measuring **reading speed in words per minute** during dyslexia assessments, in the visual identity of [Clínica de Dislexia Dra. Paula Teles](https://clinicadedislexia.com/).

Time the reading, type how many words were read, and get the score. It is built with Flutter for Android phones and tablets and for the web, in portrait and landscape; iOS and desktop builds are possible too.

<p>
  <img src="docs/screenshots/phone-portrait.png" alt="The app on a phone in portrait, in Portuguese, showing a score of 100 words per minute" height="420">
  &nbsp;
  <img src="docs/screenshots/phone-landscape.png" alt="The app on a phone in landscape, in English" height="194">
</p>

## Features

- **Stopwatch** with Start, Stop and Continue, to the tenth of a second.
- **Keypad** for the number of words read, with delete (hold to clear) and clear keys.
- **Calculate** gives the words per minute: words read ÷ reading time in minutes, counting the stopwatch's whole seconds (00:16,0 to 00:16,9 counts as 16 seconds). The score shows the values it came from, and says when they have changed since.
- **Reset** clears the time, the words and the score; it can be undone for 5 seconds.
- **Keeps the screen on** while the stopwatch runs, so the phone does not dim or lock mid-test.
- **Portuguese (Portugal) and English**, chosen from the device language, with a PT | EN switch.
- **Fits the screen** of phones in portrait or landscape, tablets and desktop browsers. On very small screens the page scrolls instead of shrinking the keys below 44 px.
- **Keyboard shortcuts** on computers: Space starts or stops, 0–9 type words, Backspace deletes, Delete clears, Enter calculates.

## Using the app

1. Tap **Start** when the reading begins.
2. Tap **Stop** when it ends. If the reading is interrupted, tap **Continue** to carry on timing.
3. Type the number of words read on the keypad.
4. Tap **Calculate**: the score appears in words per minute (ppm in Portuguese, wpm in English).
5. Tap **Reset** before the next reading.

The ⓘ button at the top explains the same steps and the formula.

## Getting started

### Requirements

The setup script works on **Linux x86-64**. It needs `bash`, `git`, `curl`, `tar`, `xz` and `unzip`, plus Google Chrome or Chromium to run the app in the browser. On other systems, [install Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer the usual way and skip to [Run the app](#run-the-app).

### Set up Flutter inside the project

```shell
./setup_venv.sh
source .venv/bin/activate
```

This downloads Flutter 3.50.1 into `.venv/` (about 3 GB) without installing anything on the computer; see [The project-local toolchain](#the-project-local-toolchain). `source .venv/bin/activate` puts `flutter` and `dart` on your `PATH` for the current terminal. Run it again in each new terminal, and leave with `deactivate`.

### Run the app

```shell
flutter run -d chrome
```

While it runs, press `r` to hot reload after changing the code, `R` to restart and `q` to quit.

To see the phone layouts, open Chrome's device toolbar (Ctrl+Shift+M) and rotate between portrait and landscape. To try the app on a real phone on the same network:

```shell
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

then open `http://<this computer's IP>:8080` on the phone.

## Building

### Android APK

Building for Android also needs a JDK and the Android SDK. To add both to `.venv/` (about 6 GB more, mostly the NDK and Gradle's caches), run once:

```shell
./setup_venv.sh --android
```

This accepts the [Android SDK license terms](https://developer.android.com/studio/terms) on your behalf. Then build:

```shell
flutter build apk
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk` and works on any phone with Android 7.0 or newer. To install it, copy the file to the phone and open it (Android asks to allow installing apps from that source), or connect the phone with USB debugging on and run `flutter install`. With the phone connected, `flutter run` runs the app on it directly.

The first build takes a few minutes while Gradle downloads its dependencies; later builds take about a minute. `flutter build apk --split-per-abi` makes three smaller APKs, one per type of phone processor, instead of one universal APK.

The APK is signed with a debug key, which is fine for installing it directly. Publishing on Google Play needs your own signing key and a unique application ID instead of `com.example.dyslexia_reading_speed_app`; see [Flutter's Android deployment guide](https://docs.flutter.dev/deployment/android).

### Web

```shell
flutter build web
```

This writes a static website to `build/web/` that any web server can host. Serve it over HTTPS so that browsers allow keeping the screen on. To host it under a sub-path, add `--base-href /path/`.

### iOS, macOS, Windows and Linux

These platforms are included but are not set up by the script:

- **iOS and macOS** need a Mac with Xcode; see [iOS deployment](https://docs.flutter.dev/deployment/ios).
- **Windows** needs Visual Studio with the C++ desktop workload.
- **Linux desktop** needs `clang`, `cmake`, `ninja` and the GTK 3 development headers from your distribution's packages.

## Development

### Tests and checks

```shell
flutter test      # unit and widget tests
flutter analyze   # static analysis
dart format lib test
```

Besides the stopwatch, keypad and score logic, the widget tests check that every layout fits without overflowing on screens from 320 × 568 to 1440 × 900, in both languages and with larger text.

### Project structure

```
lib/
  main.dart                    entry point
  app.dart                     MaterialApp, theme and language switching
  l10n/app_strings.dart        all text, in Portuguese and English
  session/                     stopwatch, word count and score logic (no UI)
  theme/brand.dart             the clinic's colours, fonts and image paths
  ui/home_page.dart            portrait and landscape layouts, keyboard shortcuts
  ui/fill_column.dart          layout that gives the keypad the free height
  ui/keep_screen_on.dart       keeps the screen on while the stopwatch runs
  ui/widgets/                  timer, keypad, score cards, header, help sheet
assets/
  fonts/                       Montserrat and Source Sans 3, with their licenses
  images/                      clinic logo and illustrations
test/                          unit and widget tests
android/ ios/ web/ linux/ macos/ windows/   platform projects
setup_venv.sh                  project-local toolchain setup
```

The app uses Flutter's [`material_ui`](https://pub.dev/packages/material_ui) package for Material widgets (Flutter 3.47 deprecated `package:flutter/material.dart` in its favour) and [`wakelock_plus`](https://pub.dev/packages/wakelock_plus) to keep the screen on.

## The project-local toolchain

`setup_venv.sh` keeps everything in `.venv/`, which git ignores:

| Folder | Contents |
| --- | --- |
| `.venv/flutter` | Flutter 3.50.1 SDK (Dart 3.14) |
| `.venv/pub-cache` | Dart packages |
| `.venv/jdk` | Temurin JDK 21 (with `--android`) |
| `.venv/android-sdk` | Android SDK 36, build tools 36.0.0, NDK 28.2 (with `--android`) |
| `.venv/home` | settings, caches and keys that the tools would otherwise write to your home folder, including Gradle's caches |
| `.venv/bin` | the `activate` script and the `flutter`, `dart` and `sdkmanager` commands |

Every download is checked against its published checksum, and running the script again only fetches what is missing. The commands in `.venv/bin` point the tools' home, cache and settings folders inside `.venv`; Java tools print `NOTE: Picked up JDK_JAVA_OPTIONS` because of this, which is expected.

To change the Flutter version, update `FLUTTER_VERSION` and `FLUTTER_SHA256` at the top of the script, delete `.venv/flutter` and run it again. To remove everything, delete the folder: `rm -rf .venv`.

## Troubleshooting

- **Something is missing or broken:** run `flutter doctor -v`. The Linux toolchain shows as missing unless you install the packages listed under [iOS, macOS, Windows and Linux](#ios-macos-windows-and-linux); that does not affect Android or web.
- **`flutter: command not found`:** run `source .venv/bin/activate` in this terminal first.
- **Start over:** `rm -rf .venv` and run the setup again.

## Credits and license

The code is released under the MIT license; see [LICENSE](LICENSE).

The logo and illustrations in `assets/images/` belong to Clínica de Dislexia Dra. Paula Teles ([clinicadedislexia.com](https://clinicadedislexia.com/)) and are not covered by the MIT license. The Montserrat and Source Sans 3 fonts are distributed under the SIL Open Font License, included in `assets/fonts/`.
