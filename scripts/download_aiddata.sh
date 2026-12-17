#!/usr/bin/env bash
# Download + verify the AidData CLG-LMIC v1.0 zip (idempotent).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p data/raw
ZIP="data/raw/AidDatas_CLG_LMIC_Dataset_v1.0.zip"
EXPECTED_SHA256="8d9dcfdaf2db9bc56e0587795e85264358d188cfbcf80ece9c2a66a66327af6e"
if [ ! -f "$ZIP" ]; then
  curl -fsSL -o "$ZIP" \
    "https://docs.aiddata.org/ad4/datasets/AidDatas_CLG_LMIC_Dataset_v1.0.zip"
fi
if command -v shasum >/dev/null 2>&1; then
  printf '%s  %s\n' "$EXPECTED_SHA256" "$ZIP" | shasum -a 256 -c -
elif command -v sha256sum >/dev/null 2>&1; then
  printf '%s  %s\n' "$EXPECTED_SHA256" "$ZIP" | sha256sum -c -
else
  echo "error: neither shasum nor sha256sum available for SHA-256 verification" >&2
  exit 1
fi
cd data/raw && unzip -o -q AidDatas_CLG_LMIC_Dataset_v1.0.zip -x "__MACOSX/*"
