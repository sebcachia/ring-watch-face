#!/bin/bash
# Builds bin/Ring.prg with the Connect IQ SDK chosen in Garmin's SDK Manager (macOS).
set -euo pipefail
cd "$(dirname "$0")"

config="$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
if [ ! -f "$config" ]; then
    echo "No Connect IQ SDK found. Install one with Garmin's SDK Manager first." >&2
    exit 1
fi
sdk="$(cat "$config")"

# Garmin wants every build signed. The key is made once and stays out of git.
if [ ! -f developer_key.der ]; then
    openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -nocrypt -outform DER -out developer_key.der
    chmod 600 developer_key.der
    echo "Made developer_key.der. Keep it to sign later versions with the same key."
fi

mkdir -p bin
"${sdk%/}/bin/monkeyc" -f monkey.jungle -d fr255m -o bin/Ring.prg -y developer_key.der -r -w -l 2
