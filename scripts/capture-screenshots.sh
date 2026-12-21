#!/bin/bash
set -euo pipefail

DEVICE=$(xcrun simctl list devices available --json | python3 -c '
import json,sys,re
data=json.load(sys.stdin)["devices"]
candidates=[]
for runtime,devices in data.items():
    if "iOS" not in runtime: continue
    for d in devices:
        if d.get("isAvailable") and "iPhone" in d["name"] and "Pro Max" in d["name"]:
            candidates.append((tuple(map(int,re.findall(r"\d+",runtime))),tuple(map(int,re.findall(r"\d+",d["name"]))),d["udid"]))
if not candidates: sys.exit("No available iPhone Pro Max simulator")
print(max(candidates)[2])
')
echo "Using simulator $DEVICE"
xcrun simctl boot "$DEVICE" || true
xcrun simctl bootstatus "$DEVICE" -b
xcodebuild -project JDScopa.xcodeproj -scheme JDScopa -destination "id=$DEVICE" \
  -derivedDataPath "$PWD/build/screenshots" CODE_SIGNING_ALLOWED=NO \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG -configuration Debug build
APP="$PWD/build/screenshots/Build/Products/Debug-iphonesimulator/JDScopa.app"
BUNDLE=com.jeckodevelopment.jdscopa
xcrun simctl uninstall "$DEVICE" "$BUNDLE" || true
xcrun simctl install "$DEVICE" "$APP"
xcrun simctl status_bar "$DEVICE" override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
mkdir -p screenshots
xcrun simctl launch "$DEVICE" "$BUNDLE"
sleep 5
xcrun simctl io "$DEVICE" screenshot screenshots/01-home.png
xcrun simctl terminate "$DEVICE" "$BUNDLE"
xcrun simctl launch "$DEVICE" "$BUNDLE" -jd-screenshot-setup
sleep 5
xcrun simctl io "$DEVICE" screenshot screenshots/02-nuova-partita.png
xcrun simctl terminate "$DEVICE" "$BUNDLE"
xcrun simctl launch "$DEVICE" "$BUNDLE" -jd-screenshot-game
sleep 5
xcrun simctl io "$DEVICE" screenshot screenshots/03-tavolo.png
xcrun simctl terminate "$DEVICE" "$BUNDLE"

# App Store screenshots must not contain alpha channels.
for png in screenshots/0*.png; do
  jpg="${png%.png}.jpg"
  sips -s format jpeg -s formatOptions 100 "$png" --out "$jpg" >/dev/null
  rm "$png"
done
