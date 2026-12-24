# apk/ — BoundaryBuddy release artifacts

This folder documents the Android release artifact for BoundaryBuddy. The APK is built by
CI (`.github/workflows/build-apk.yml`) and attached to the repository's latest GitHub
Release; a copy is generated locally at `apk/BoundaryBuddy.apk` after a local build or
download. Generated APK/AAB files are build artifacts and should not be edited by hand.

## Current release

- **Release tag:** `v0.1.0` (latest release)
- **Asset name:** `BoundaryBuddy.apk`
- **Version / package:** `0.1.0+1` / `com.example.boundary_buddy`
- **Application label:** BoundaryBuddy
- **Release page:** <https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest>
- **Direct download:** <https://github.com/SOCS-Elite-WR-2027/26BCS061/releases/latest/download/BoundaryBuddy.apk>
- **File size:** `51,987,310` bytes (about 49.6 MiB; Flutter reports `52.0MB`)
- **SHA-256:** `c105654d37ef9452319e643a9080ba5d72dc66645041515d757e0fbaa4fb99eb`
- **Minimum Android SDK:** 24 (Android 7.0) — Flutter 3.50.4 default (`flutter.minSdkVersion = 24`) used by the generated Android project; not independently confirmed by installing on an API 24 device
- **Build provenance:** GitHub Actions run [`51517095248`](https://github.com/SOCS-Elite-WR-2027/26BCS061/actions/runs/51517095248) on `main-2` at commit `d00e4e6`; `flutter analyze` passed with no issues, `flutter test` passed 26/26 tests, and `flutter build apk --release` succeeded. Checksum is from the workflow `Collect APK` step (`sha256sum`); GitHub's Releases API reports asset `BoundaryBuddy.apk` as `uploaded` with the same 51,987,310-byte size.

The APK is signed with the Flutter debug signing configuration. Configure a production
keystore before distributing production-signed builds or publishing to Google Play.

## Install on an Android phone

### Option A — ADB (USB debugging)

1. Enable **Developer options → USB debugging** on the phone and connect it by USB.
2. Confirm the device is visible:
   ```powershell
   adb devices
   ```
3. Install the APK:
   ```powershell
   adb install -r apk\BoundaryBuddy.apk
   ```
4. If updating from an older build fails, uninstall the previous package first:
   ```powershell
   adb uninstall com.example.boundary_buddy
   ```

### Option B — On-device install

1. Download `BoundaryBuddy.apk` from the latest GitHub Release (or copy the built file from
   `apk/BoundaryBuddy.apk`).
2. Open the file with the phone's file manager and allow "Install unknown apps" for that
   file manager when prompted.
3. Open **BoundaryBuddy**. No account or internet connection is needed.

Optional spoken practice requires the Android microphone permission and an on-device speech
recognition service. The app remains fully usable with typed replies when speech
recognition is unavailable or permission is denied.

## Verify the download

Compare the downloaded file's SHA-256 and size with the values in the latest release notes
(and `README.md` in this repository):

```powershell
Get-FileHash .\BoundaryBuddy.apk -Algorithm SHA256
(Get-Item .\BoundaryBuddy.apk).Length
```

## Rebuild the APK

From a Flutter-enabled checkout with the Android SDK and Java 17:

```powershell
cd Source-Code

# Only needed if Source-Code/android is absent; generate outside the project so
# existing app files are not overwritten, then copy android/ in
flutter create --platforms=android --project-name boundary_buddy --org com.example "$env:TEMP\boundary_buddy_platform"
Copy-Item "$env:TEMP\boundary_buddy_platform\android" .\android -Recurse

flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\BoundaryBuddy.apk
```

Before building, ensure `android/app/src/main/AndroidManifest.xml` includes the
`RECORD_AUDIO` permission, the `android.speech.RecognitionService` queries entry, and
`android:label="BoundaryBuddy"` as described in `Source-Code/README.md`. Never commit
`android/local.properties`, `build/`, or `.dart_tool/`.

The GitHub Actions workflow automates the same steps and can be triggered manually:

```powershell
gh workflow run build-apk.yml --ref main-2 -f release_tag=v0.1.0
```
