# ClipSync for Android

Native Jetpack Compose app for [ClipSync](https://github.com/Jeon1691/clipsync).
Pair with the desktop CLI using a 6-digit code. The E2EE protocol lives in Rust
and is loaded as `libclipsync_mobile.so` through UniFFI + JNA.

Default relay: `https://clipsync.develicit.dev`

A foreground service keeps clipboard sync running and starts again after reboot.

## Build

1. Clone this repo next to the core library:

   ```bash
   git clone https://github.com/Jeon1691/clipsync.git
   git clone https://github.com/Jeon1691/clipsync-android.git
   ```

2. Build the JNI library and Kotlin bindings (needs [cargo-ndk](https://github.com/bbqsrc/cargo-ndk) and the Android NDK):

   ```bash
   cargo install cargo-ndk
   ./scripts/sync-core.sh
   ```

3. Open this directory in Android Studio and run on a device.

Pair with `clipsync room create` / `clipsync room join` on a computer.

## Layout

```
app/src/main/java/dev/clipsync/app/     # Compose UI + clipboard + service
app/src/main/java/uniffi/clipsync_mobile/  # UniFFI Kotlin (regenerated)
scripts/sync-core.sh
```

### Android native build and relay verification

Install Android NDK **28.2.13676358** and SDK Build Tools **35.0.0**, then
`rustup target add aarch64-linux-android`. Run `scripts/sync-core.sh` to
regenerate Kotlin bindings and rebuild the ARM64 release library with the
pinned NDK. This app currently packages ARM64 only. After building the APK,
run `scripts/check-apk-16k.sh path/to/app.apk` to verify both APK ZIP alignment
and every packaged ELF LOAD segment. Confirm runtime behavior on a 16 KiB
device; the static check does not establish runtime compatibility on its own.

**Check relay** is a user-triggered GET to the configured relay's `/healthz`
through the same native Rust TLS client as pairing. It does not create a
room, send a pairing token, or access the clipboard. Android uses the system
trust store and hostname verification. The app does not trust bundled
development roots or use `CLIPSYNC_CA_FILE` on Android. Use a publicly trusted
HTTPS endpoint if you need to exercise the normal app path.

License: MIT
