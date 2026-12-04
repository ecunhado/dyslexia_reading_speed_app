#!/usr/bin/env bash
# Creates a self-contained Flutter environment in ./.venv — nothing is installed
# system-wide and nothing is written to your real home directory.
#
#   ./setup_venv.sh                # Flutter SDK (re-running is safe)
#   ./setup_venv.sh --android      # also a JDK and the Android SDK, to build APKs
#   source .venv/bin/activate      # puts the local flutter and dart on PATH
#   deactivate                     # undo
#
# To remove everything: rm -rf .venv
set -euo pipefail

FLUTTER_VERSION="3.50.1"
FLUTTER_SHA256="4ad17fc8462fbcef2ba19ff4a78c0a16b7147fde1add8578e267ea62cdb92678"

# Android toolchain, installed with --android.
JDK_URL="https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_x64_linux_hotspot_21.0.13.1_2.tar.gz"
JDK_SHA256="bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip"
CMDLINE_TOOLS_SHA1="004febf4fc1c08a429c3a8bb9811ce5b48c69652"
# The versions Flutter 3.50 builds with (compileSdk 36, NDK 28.2).
ANDROID_PACKAGES=("platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358")

WITH_ANDROID=false
for arg in "$@"; do
  case "$arg" in
    --android) WITH_ANDROID=true ;;
    -h | --help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg (see --help)" >&2; exit 2 ;;
  esac
done

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$PROJECT_DIR/.venv"
SDK="$VENV/android-sdk"

mkdir -p "$VENV/bin" "$VENV/home" "$VENV/pub-cache"

if [ ! -x "$VENV/flutter/bin/flutter" ]; then
  archive="$VENV/flutter.tar.xz"
  echo "Downloading Flutter $FLUTTER_VERSION (~1 GB)..."
  curl -fL --progress-bar -o "$archive" \
    "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
  echo "$FLUTTER_SHA256  $archive" | sha256sum -c -
  echo "Extracting..."
  tar -xJf "$archive" -C "$VENV"
  rm -f "$archive"
fi

if $WITH_ANDROID; then
  if [ ! -x "$VENV/jdk/bin/java" ]; then
    archive="$VENV/jdk.tar.gz"
    echo "Downloading JDK 21 (~210 MB)..."
    curl -fL --progress-bar -o "$archive" "$JDK_URL"
    echo "$JDK_SHA256  $archive" | sha256sum -c -
    mkdir -p "$VENV/jdk"
    tar -xzf "$archive" -C "$VENV/jdk" --strip-components=1
    rm -f "$archive"
  fi

  if [ ! -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ]; then
    archive="$VENV/cmdline-tools.zip"
    echo "Downloading Android command-line tools (~170 MB)..."
    curl -fL --progress-bar -o "$archive" "$CMDLINE_TOOLS_URL"
    echo "$CMDLINE_TOOLS_SHA1  $archive" | sha1sum -c -
    rm -rf "$SDK/cmdline-tools"
    mkdir -p "$SDK/cmdline-tools"
    unzip -q "$archive" -d "$SDK/cmdline-tools"
    mv "$SDK/cmdline-tools/cmdline-tools" "$SDK/cmdline-tools/latest"
    rm -f "$archive"
  fi

  echo "Installing Android SDK packages (~2 GB on disk, mostly the NDK)..."
  echo "Using --android accepts the Android SDK license terms; they are kept in $SDK/licenses."
  sdkmanager=("$SDK/cmdline-tools/latest/bin/sdkmanager" "--sdk_root=$SDK")
  # sdkmanager keeps settings in the home folder: point it inside .venv.
  (
    export JAVA_HOME="$VENV/jdk" HOME="$VENV/home" ANDROID_USER_HOME="$VENV/home/.android"
    export JDK_JAVA_OPTIONS="\"-Duser.home=$VENV/home\""
    set +o pipefail
    yes | "${sdkmanager[@]}" --licenses >/dev/null
    "${sdkmanager[@]}" "${ANDROID_PACKAGES[@]}"
  )
fi

# Shared environment for the wrappers: HOME, XDG folders, the pub and Gradle
# caches and the Android tools all point inside .venv, so Flutter's settings,
# caches and keys never land in your real home directory.
cat > "$VENV/bin/_env.sh" <<'EOF'
VENV="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Keep X11 auth working for browsers launched by Flutter once HOME is changed.
if [ -z "${XAUTHORITY:-}" ] && [ -f "$HOME/.Xauthority" ]; then
  export XAUTHORITY="$HOME/.Xauthority"
fi
export HOME="$VENV/home"
export XDG_CONFIG_HOME="$VENV/home/.config"
export XDG_CACHE_HOME="$VENV/home/.cache"
export XDG_DATA_HOME="$VENV/home/.local/share"
export PUB_CACHE="$VENV/pub-cache"
if [ -d "$VENV/jdk" ]; then
  export JAVA_HOME="$VENV/jdk"
fi
if [ -d "$VENV/android-sdk" ]; then
  export ANDROID_HOME="$VENV/android-sdk"
  export ANDROID_SDK_ROOT="$VENV/android-sdk"
fi
# Java ignores $HOME and reads the home folder from the user account, so
# point Gradle, the Android build tools and every JVM inside .venv explicitly.
export GRADLE_USER_HOME="$VENV/home/.gradle"
export ANDROID_USER_HOME="$VENV/home/.android"
export JDK_JAVA_OPTIONS="\"-Duser.home=$VENV/home\""
if [ -z "${CHROME_EXECUTABLE:-}" ]; then
  CHROME_EXECUTABLE="$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)"
  export CHROME_EXECUTABLE
fi
EOF

write_wrapper() { # name, target relative to .venv
  cat > "$VENV/bin/$1" <<EOF
#!/usr/bin/env bash
source "\$(dirname "\${BASH_SOURCE[0]}")/_env.sh"
exec "\$VENV/$2" "\$@"
EOF
  chmod +x "$VENV/bin/$1"
}
write_wrapper flutter flutter/bin/flutter
write_wrapper dart flutter/bin/dart
if [ -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ]; then
  write_wrapper sdkmanager android-sdk/cmdline-tools/latest/bin/sdkmanager
fi

cat > "$VENV/bin/activate" <<'EOF'
# Usage: source .venv/bin/activate      (undo with: deactivate)
_FLUTTER_VENV="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
deactivate() {
  export PATH="$_FLUTTER_VENV_OLD_PATH"
  PS1="$_FLUTTER_VENV_OLD_PS1"
  unset _FLUTTER_VENV _FLUTTER_VENV_OLD_PATH _FLUTTER_VENV_OLD_PS1
  unset -f deactivate
  hash -r 2>/dev/null || true
}
_FLUTTER_VENV_OLD_PATH="$PATH"
_FLUTTER_VENV_OLD_PS1="${PS1:-}"
export PATH="$_FLUTTER_VENV/bin:$PATH"
PS1="(flutter-venv) ${PS1:-}"
hash -r 2>/dev/null || true
EOF

# Opt out of analytics (stored inside .venv/home thanks to the wrapper).
"$VENV/bin/flutter" --disable-analytics >/dev/null 2>&1 || true

echo
echo "Done. Next:"
echo "  source .venv/bin/activate"
echo "  flutter run -d chrome"
if $WITH_ANDROID; then
  echo "  flutter build apk"
fi
