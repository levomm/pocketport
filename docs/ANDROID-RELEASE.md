# PocketPort for Android · OSX01

![Scan, prepare and open Termux](../assets/termux-flow.jpg)

## First run

Install the signed APK from [Releases](https://github.com/levomm/pocketport/releases). Android 8 or later is required. If an earlier development build has a different signature, Android blocks the upgrade. Save any local data before uninstalling that build.

Install [Termux](https://f-droid.org/packages/com.termux/) separately. In Termux, run the commands below once.

```sh
pkg update
pkg install git python
git clone https://github.com/levomm/pocketport
cd pocketport
python -m pip install -e .
pocketport doctor
pocketport serve
```

Leave Termux running and open PocketPort. Start the bridge again with `pocketport serve` after restarting Termux. Try `httpie/cli` as a first repository. Review the plan before preparing a workspace. Inspect commands before pasting them into Termux.

## Data flow

The Android companion sends repository names to the local HTTP bridge on 127.0.0.1:33343. The bridge contacts GitHub and can download repository files to your Termux workspace. Use public repositories and avoid credentials in URLs. A handoff can write a command to Android's clipboard. No OSX01 account is required. Other apps can reach local ports. Stop the bridge with Ctrl+C when finished.

## Maintainers

The Android and Python versions are independent. Increment versionCode and versionName in android-companion/app/build.gradle.kts and update the phone label. Test the signed build before tagging the merged commit with android-v followed by its three-part version. The release workflow checks the package and version, signs with POCKETPORT_KEYSTORE (base64) and POCKETPORT_PASSWORD, verifies the APK, and attaches SHA256SUMS. Keep the signing identity stable. Never commit a key or password.

### osZ fallback

When hosted runners are unavailable, use a trusted checkout on the signing host with Java 21, Android SDK 36, Gradle 9.8.0 and authenticated GitHub CLI. Set JAVA_HOME and ANDROID_HOME and put Gradle on PATH or set GRADLE_BIN to its executable. Keep the keystore and pass file in the signing user's private configuration directory. The script uses a separate mobile-v tag so it does not trigger a duplicate hosted release.

```sh
scripts/android-release.sh build
# Install and test the resulting signed APK before publishing.
scripts/android-release.sh publish
```

The publish step checks the tested APK checksum and signature and requires a clean commit matching its upstream branch. The tag and public release are created together.

### 0.4.0 validation

The screenshots show a 720 × 1560 Android 16 emulator. For connected views, ADB reverse linked the emulator's loopback port to PocketPort Core 0.3.11 on Linux. HTTPie was scanned as a public repository. This test checks communication and plan rendering. It does not establish that HTTPie runs in Termux on every phone.
