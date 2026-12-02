#!/usr/bin/env bash
# Under-The-See: watchOS / iOS 시뮬레이터 빌드, 설치, 실행, 화면 캡처
set -u
source "$GITHUB_WORKSPACE/scripts/common.sh"
O="$GITHUB_WORKSPACE/out/Under-The-See"
mkdir -p "$O"
cd ~

# Xcode 선택(가장 최신)
XC=$(ls -d /Applications/Xcode_*.app 2>/dev/null | sort -V | tail -1)
echo "Xcode: $XC"; sudo xcode-select -s "$XC/Contents/Developer" || true
xcrun simctl list runtimes > "$O/_runtimes.txt" 2>&1

shot "$O/01-clone.txt" ~ git clone https://github.com/duckgii/Under-The-See.git
shot "$O/02-ls.txt" ~/Under-The-See ls
shot "$O/03-xcode-version.txt" ~ xcodebuild -version
shot "$O/04-list.txt" ~/Under-The-See xcodebuild -list -project diving_v3.xcodeproj

# 워치 앱 빌드
shot "$O/05-build-watch.txt" ~/Under-The-See 'xcodebuild -project diving_v3.xcodeproj -scheme "diving_v3 watch Watch App" -destination "generic/platform=watchOS Simulator" -derivedDataPath build CODE_SIGNING_ALLOWED=NO build'
# iOS 앱 빌드
shot "$O/06-build-ios.txt" ~/Under-The-See 'xcodebuild -project diving_v3.xcodeproj -scheme diving_v3 -destination "generic/platform=iOS Simulator" -derivedDataPath build CODE_SIGNING_ALLOWED=NO build'
ls -R ~/Under-The-See/build/Build/Products > "$O/_products.txt" 2>&1

# 사용할 시뮬레이터 고르기
pick() { xcrun simctl list -j devices available | python3 -c "
import json,sys
d=json.load(sys.stdin)['devices']
kw=sys.argv[1]
c=[(rt,x) for rt,xs in d.items() for x in xs if kw in x['name']]
c.sort(key=lambda t:t[0])
print(c[-1][1]['udid'] if c else '')" "$1"; }
W=$(pick "Apple Watch")
P=$(pick "iPhone 16")
[ -z "$P" ] && P=$(pick "iPhone")
echo "watch=$W phone=$P" | tee "$O/_devices.txt"
xcrun simctl list devices available >> "$O/_devices.txt" 2>&1

# 워치 시뮬레이터
shot "$O/07-sim-list.txt" ~ 'xcrun simctl list devices available | grep -A6 -- "-- watchOS"'
xcrun simctl boot "$W"; xcrun simctl bootstatus "$W" -b > /dev/null 2>&1
open -a Simulator --args -CurrentDeviceUDID "$W" || true
shot "$O/08-install-watch.txt" ~/Under-The-See "xcrun simctl install booted 'build/Build/Products/Debug-watchsimulator/diving_v3 watch Watch App.app'"
shot "$O/09-launch-watch.txt" ~/Under-The-See "xcrun simctl launch booted duckgii.diving-v3.watchkitapp"
sleep 12
xcrun simctl io "$W" screenshot "$O/watch-screen.png" || true
screencapture -x "$O/_desktop-watch.png" || true

# iPhone 시뮬레이터
xcrun simctl boot "$P"; xcrun simctl bootstatus "$P" -b > /dev/null 2>&1
shot "$O/10-install-ios.txt" ~/Under-The-See "xcrun simctl install $P build/Build/Products/Debug-iphonesimulator/diving_v3.app"
shot "$O/11-launch-ios.txt" ~/Under-The-See "xcrun simctl launch $P duckgii.diving-v3"
sleep 8
xcrun simctl io "$P" screenshot "$O/ios-screen.png" || true

# Xcode에서 프로젝트 열기(화면 캡처는 실패해도 진행)
open -a "$XC" ~/Under-The-See/diving_v3.xcodeproj || true
sleep 60
screencapture -x "$O/_desktop-xcode.png" || true
