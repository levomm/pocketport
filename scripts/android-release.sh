#!/usr/bin/env bash
# Manual trigger for a fully scripted release on a trusted signing host.
set -euo pipefail
umask 077
cd "$(git rev-parse --show-toplevel)"
: "${ANDROID_HOME:?Set ANDROID_HOME}" "${JAVA_HOME:?Set JAVA_HOME}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/build-tools/36.0.0:$PATH"
mode=${1:-build}
[[ "$mode" == build || "$mode" == publish ]]
[[ -z "$(git status --porcelain)" ]] || { echo "Commit changes first"; exit 1; }
rev=$(git rev-parse HEAD)
dir="${HOME}/.config/pocketport-signing"
out="${HOME}/pocketport-releases/$rev"
if [[ "$mode" == build ]]; then
  "${GRADLE_BIN:-gradle}" -p android-companion --max-workers=2 -Pkotlin.compiler.execution.strategy=in-process :app:testDebugUnitTest :app:assembleRelease
  mkdir -p "$out"
  apksigner sign --ks "$dir/release.jks" --ks-pass file:"$dir/pass" --out "$out/signed.apk" android-companion/app/build/outputs/apk/release/app-release-unsigned.apk
  apksigner verify --print-certs "$out/signed.apk"
  sha256sum "$out/signed.apk" >"$out/verified"
  echo "Test $out/signed.apk then run this script with publish."
  exit
fi
sha256sum -c "$out/verified"
apksigner verify "$out/signed.apk"
info=$(aapt dump badging "$out/signed.apk")
[[ "$info" == *"package: name='app.pocketport.companion'"* ]]
v=$(sed -n "1s/.*versionName='\([^']*\)'.*/\1/p" <<< "$info")
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$(git rev-parse '@{u}')" == "$rev" ]]
cd "$out"
cp signed.apk "PocketPort-$v.apk"
sha256sum "PocketPort-$v.apk" >SHA256SUMS
gh release create "mobile-v$v" -R levomm/pocketport --target "$rev" --title "PocketPort Android $v" --notes "Signed Android companion by OSX01. Requires Android 8+ and the local Termux bridge. [Setup and privacy](https://github.com/levomm/pocketport/blob/$rev/docs/ANDROID-RELEASE.md)" "PocketPort-$v.apk" SHA256SUMS
