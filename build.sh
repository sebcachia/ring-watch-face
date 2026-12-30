#!/bin/bash
# Builds with the Connect IQ SDK chosen in Garmin's SDK Manager (macOS).
#   ./build.sh           bin/Ring-fr255m.prg
#   ./build.sh fr265     bin/Ring-fr265.prg, for any id in manifest.xml
#   ./build.sh all       every watch in manifest.xml, four at a time
set -euo pipefail
cd "$(dirname "$0")"

config="$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
if [ ! -f "$config" ]; then
    echo "No Connect IQ SDK found. Install one with Garmin's SDK Manager first." >&2
    exit 1
fi
sdk="$(cat "$config")"
export monkeyc="${sdk%/}/bin/monkeyc"

# Garmin wants every build signed. The key is made once and stays out of git.
if [ ! -f developer_key.der ]; then
    openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -nocrypt -outform DER -out developer_key.der
    chmod 600 developer_key.der
    echo "Made developer_key.der. Keep it to sign later versions with the same key."
fi

# Each watch gets its own work folder, because the compiler writes helper files next to the result.
build() {
    local work="bin/work/$1"
    mkdir -p "$work"
    if "$monkeyc" -f monkey.jungle -d "$1" -o "$work/Ring.prg" -y developer_key.der -r -l 2 > "$work/log.txt" 2>&1; then
        mv "$work/Ring.prg" "bin/Ring-$1.prg"
        echo "bin/Ring-$1.prg"
    else
        echo "FAILED: $1" >&2
        cat "$work/log.txt" >&2
        return 1
    fi
}
export -f build

if [ "${1:-}" = "all" ]; then
    sed -n 's/.*<iq:product id="\([^"]*\)".*/\1/p' manifest.xml | xargs -P 4 -I {} bash -c 'build {}'
else
    build "${1:-fr255m}"
fi
