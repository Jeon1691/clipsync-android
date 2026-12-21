#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 1 || ! -f "$1" ]]; then
  echo "usage: $0 path/to/app.apk" >&2
  exit 2
fi
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Library/Android/sdk}}"
case "$(uname -s)" in
  Darwin) host=darwin-x86_64 ;;
  Linux) host=linux-x86_64 ;;
  *) echo "Unsupported host" >&2; exit 2 ;;
esac
READELF="$SDK/ndk/28.2.13676358/toolchains/llvm/prebuilt/$host/bin/llvm-readelf"
ZIPALIGN="$SDK/build-tools/35.0.0/zipalign"
"$ZIPALIGN" -c -P 16 4 "$1"
python3 - "$READELF" "$1" <<'PY'
from pathlib import Path
import subprocess
import sys
import tempfile
from zipfile import ZipFile

readelf, apk = sys.argv[1:]
with ZipFile(apk) as archive, tempfile.TemporaryDirectory() as temporary:
    libraries = [entry for entry in archive.namelist()
                 if entry.startswith("lib/") and entry.endswith(".so")]
    required = {"lib/arm64-v8a/libclipsync_mobile.so", "lib/arm64-v8a/libjnidispatch.so"}
    if not required <= set(libraries) or len(libraries) != len(set(libraries)):
        raise SystemExit("missing or duplicate native libraries")
    for path in libraries:
        if not path.startswith("lib/arm64-v8a/"):
            raise SystemExit(f"unexpected native ABI: {path}")
        file = Path(temporary) / "checking.so"
        file.write_bytes(archive.read(path))
        segments = subprocess.check_output([readelf, "-lW", file], text=True)
        loads = [line.split() for line in segments.splitlines() if line.strip().startswith("LOAD ")]
        if not loads or any(int(load[-1], 16) < 16384
                            or (int(load[1], 16) - int(load[2], 16)) % 16384
                            for load in loads):
            raise SystemExit(f"unaligned ELF LOAD segment: {path}")
        print(f"16 KiB LOAD/ZIP: {path}")
PY
