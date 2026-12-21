#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
echo "=== HOST ==="; uname -a; cat /etc/os-release | head -5
echo "=== mkarchiso ==="; command -v mkarchiso || { echo "Falta archiso en el runner"; exit 1; }
mkarchiso --version || true
sudo mkarchiso -v -w work -o out archiso/profile 2>&1 | tee build.log
ISO=$(find out -name '*.iso' | head -1)
[[ -n "$ISO" ]] || { echo "No se genero ISO"; exit 1; }
BZ=$(stat -c %s "$ISO"); echo "ISO=$ISO BYTES=$BZ" | tee iso-size.txt
sha256sum "$ISO" | tee sha256.txt
LIMIT=$((15*100*1000*1000)); echo "LIMIT_1500MB=$LIMIT"
[[ "$BZ" -le "$LIMIT" ]] && echo "ISO_SIZE_OK" || { echo "ISO_EXCEEDS_1.5GB bytes=$BZ limit=$LIMIT"; exit 2; }
