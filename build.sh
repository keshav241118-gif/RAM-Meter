#!/bin/zsh
# zsh build.sh             build, install to ~/Applications, start it now and at every login
# zsh build.sh uninstall   stop it and remove the app and its login item
set -e
cd "$(dirname "$0")"

ID=com.local.rammeter
APP="$HOME/Applications/RAM Meter.app"
PLIST="$HOME/Library/LaunchAgents/$ID.plist"

if [[ "$1" == uninstall ]]; then
  launchctl bootout "gui/$UID/$ID" 2>/dev/null || true
  rm -rf "$APP" "$PLIST"
  echo "Uninstalled"
  exit 0
fi

xcode-select -p >/dev/null 2>&1 || { echo "Apple's Command Line Tools are needed first. Run: xcode-select --install"; exit 1; }
launchctl bootout "gui/$UID/$ID" 2>/dev/null || true
mkdir -p "$APP/Contents/MacOS" "$HOME/Library/LaunchAgents"
clang -Os -fobjc-arc -Wall -Wextra -Wno-unused-parameter -mmacosx-version-min=14.0 \
  -framework AppKit -Wl,-dead_strip -o "$APP/Contents/MacOS/RAMMeter" RAMMeter.m

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>RAM Meter</string>
  <key>CFBundleIdentifier</key><string>$ID</string>
  <key>CFBundleExecutable</key><string>RAMMeter</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
codesign --force -s - "$APP"
codesign --verify --strict "$APP"

# Starts at login and restarts after a crash, but stays closed if you choose Quit.
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$ID</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/RAMMeter</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>ProcessType</key><string>Interactive</string>
</dict></plist>
EOF

for _ in {1..10}; do launchctl bootstrap "gui/$UID" "$PLIST" 2>/dev/null && break; sleep 0.5; done     # the old copy may take a moment to stop
launchctl print "gui/$UID/$ID" >/dev/null 2>&1 || { echo "Installed, but macOS didn't start it. Open it from the Applications folder in your home folder."; exit 1; }
echo "Installed and running"
