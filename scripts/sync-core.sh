#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CORE="${CLIPSYNC_CORE:-$ROOT/../clipsync}"
if [[ ! -f "$CORE/crates/clipsync-mobile/Cargo.toml" ]]; then
  echo "Clone https://github.com/Jeon1691/clipsync next to this repo, or set CLIPSYNC_CORE" >&2
  exit 1
fi
cd "$CORE"
cargo build --locked -p clipsync-mobile
HOST_LIB="$CORE/target/debug/libclipsync_mobile.dylib"
if [[ ! -f "$HOST_LIB" ]]; then
  HOST_LIB="$CORE/target/debug/libclipsync_mobile.so"
fi
mkdir -p "$ROOT/app/src/main/java" "$ROOT/app/src/main/jniLibs"
cargo run --locked -q -p clipsync-mobile --bin uniffi-bindgen -- generate \
  --library "$HOST_LIB" --language kotlin --out-dir "$ROOT/app/src/main/java" --no-format
# Normalize trailing whitespace in the generated Kotlin with no semantic edits.
GENERATED="$ROOT/app/src/main/java/uniffi/clipsync_mobile/clipsync_mobile.kt"
sed -E 's/[[:blank:]]+$//' "$GENERATED" > "$GENERATED.tmp"
mv "$GENERATED.tmp" "$GENERATED"
# r28 builds with flexible (including 16 KiB) pages by default.
NDK_VERSION=28.2.13676358
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Library/Android/sdk}}"
NDK="$SDK/ndk/$NDK_VERSION"
case "$(uname -s)" in
  Darwin) TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/bin" ;;
  Linux) TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin" ;;
  *) echo "Unsupported Android native build host" >&2; exit 1 ;;
esac
if [[ ! -x "$TOOLCHAIN/aarch64-linux-android26-clang" ]]; then
  echo "Install Android NDK $NDK_VERSION and set ANDROID_HOME or ANDROID_SDK_ROOT" >&2
  exit 1
fi
export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$TOOLCHAIN/aarch64-linux-android26-clang"
export CC_aarch64_linux_android="$CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER"
export AR_aarch64_linux_android="$TOOLCHAIN/llvm-ar"
cargo build --locked --target aarch64-linux-android -p clipsync-mobile --lib --release
mkdir -p "$ROOT/app/src/main/jniLibs/arm64-v8a"
cp "$CORE/target/aarch64-linux-android/release/libclipsync_mobile.so" \
   "$ROOT/app/src/main/jniLibs/arm64-v8a/libclipsync_mobile.so"
echo "Android bindings and ARM64 native library updated."
