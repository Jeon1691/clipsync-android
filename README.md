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

License: MIT
