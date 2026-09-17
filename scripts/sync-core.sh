#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CORE="${CLIPSYNC_CORE:-$ROOT/../clipsync}"
if [[ ! -f "$CORE/crates/clipsync-mobile/Cargo.toml" ]]; then
  echo "Clone https://github.com/Jeon1691/clipsync next to this repo, or set CLIPSYNC_CORE" >&2
  exit 1
fi
cd "$CORE"
cargo build -p clipsync-mobile
HOST_LIB="$CORE/target/debug/libclipsync_mobile.dylib"
if [[ ! -f "$HOST_LIB" ]]; then
  HOST_LIB="$CORE/target/debug/libclipsync_mobile.so"
fi
mkdir -p "$ROOT/app/src/main/java" "$ROOT/app/src/main/jniLibs"
cargo run -q -p clipsync-mobile --bin uniffi-bindgen -- generate \
  --library "$HOST_LIB" --language kotlin --out-dir "$ROOT/app/src/main/java" --no-format
if command -v cargo-ndk >/dev/null 2>&1; then
  cargo ndk -t arm64-v8a -o "$ROOT/app/src/main/jniLibs" build -p clipsync-mobile --release
else
  echo "cargo-ndk not found; Kotlin bindings updated, skip .so (cargo install cargo-ndk)" >&2
fi
echo "Android bindings updated."
