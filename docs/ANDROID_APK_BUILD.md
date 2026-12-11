# Android APK build

The `Android ARM64` export preset builds a debug APK for 64-bit Android devices. GitHub Actions runs the export when code is pushed to `main` or `codex/android-apk-build`, and uploads the APK as an Actions artifact named `SHES-OF-THE-SILENT-WORLD-Android-ARM64-debug`.

The artifact is for testing and is debug-signed. It is not a Play Store release build.

To export locally, install Godot 4.7.2 with its export templates, JDK 17, and the Android SDK/NDK packages listed in `.github/workflows/android-apk.yml`, then run:

```sh
godot --headless --editor --path . --quit
godot --headless --path . --export-debug "Android ARM64" build/SHES_OF_THE_SILENT_WORLD.apk
```
