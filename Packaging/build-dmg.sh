#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
name='Dox Off'
rm -f 'Dox-Off.dmg' 'Packaging/Dox-Off-rw.dmg'
hdiutil create -quiet -size 100m -fs HFS+ -volname "$name" 'Packaging/Dox-Off-rw.dmg'
mkdir -p 'Packaging/mount'
hdiutil attach -quiet -readwrite -noverify -noautoopen -mountpoint 'Packaging/mount' 'Packaging/Dox-Off-rw.dmg'
cp -R '.build/Build/Products/Release/Dox Off.app' 'Packaging/mount/'
ln -s /Applications 'Packaging/mount/Applications'
mkdir -p 'Packaging/mount/.background'
cp 'Packaging/dmg-background.png' 'Packaging/mount/.background/background.png'
chflags hidden 'Packaging/mount/.background'
osascript <<'APPLESCRIPT'
tell application "Finder"
    tell disk "mount"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set bounds of container window to {100, 100, 860, 600}
        set theViewOptions to the icon view options of container window
        set arrangement of theViewOptions to not arranged
        set icon size of theViewOptions to 108
        set background picture of theViewOptions to file ".background:background.png"
        set position of item "Dox Off.app" of container window to {190, 350}
        set position of item "Applications" of container window to {570, 350}
        close
    end tell
end tell
APPLESCRIPT
sync
hdiutil detach -quiet 'Packaging/mount'
hdiutil convert -quiet 'Packaging/Dox-Off-rw.dmg' -format UDZO -o 'Dox-Off.dmg'
rm -f 'Packaging/Dox-Off-rw.dmg'
rmdir 'Packaging/mount'
