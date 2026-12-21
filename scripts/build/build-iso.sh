#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
PROFILE="$ROOT/archiso/profile"
OUT=${OUT:-"$ROOT/out"}
WORK=${WORK:-"$ROOT/work"}
MAX_ISO_BYTES=1500000000
mkdir -p "$OUT" "$WORK" "$ROOT/evidence"
exec > >(tee "$ROOT/evidence/build.log") 2>&1
trap 'rc=$?; echo "BUILD_EXIT_STATUS=$rc"; exit "$rc"' EXIT

pacman -Syu --noconfirm --needed archiso qemu-system-x86 edk2-ovmf
RELENG=/usr/share/archiso/configs/releng
[[ -f "$RELENG/profiledef.sh" ]] || { echo "official archiso releng profile missing" >&2; exit 1; }
# Start with the distribution-provided releng profile; overlay only TsundereOS-owned files.
BUILD_PROFILE="$WORK/profile"
rm -rf "$BUILD_PROFILE"
mkdir -p "$BUILD_PROFILE"
cp -a "$PROFILE/." "$BUILD_PROFILE/"
# Fase 1 NO hereda el set completo de rescate de releng (eso dispara la ISO >1.5GB).
# Partimos del perfil propio y solo tomamos de releng lo imprescindible de boot/instalador si falta en el perfil.
for f in "$RELENG/bootmodes" "$RELENG/syslinux" "$RELENG/efiboot"; do :; done
# Asegurar syslinux/efiboot del perfil oficial si el propio no los trae completos
cp -a "$RELENG/syslinux/." "$BUILD_PROFILE/syslinux/" 2>/dev/null || true
cp -a "$RELENG/efiboot/." "$BUILD_PROFILE/efiboot/" 2>/dev/null || true
cp -a "$PROFILE/syslinux/." "$BUILD_PROFILE/syslinux/" 2>/dev/null || true
cp -a "$PROFILE/efiboot/." "$BUILD_PROFILE/efiboot/" 2>/dev/null || true
# Lista final = solo paquete propio recortado (fuente: archiso/profile/packages.tsundere.x86_64)
sed '/^[[:space:]]*#/d; /^[[:space:]]*$/d' "$PROFILE/packages.tsundere.x86_64" | sort -u > "$BUILD_PROFILE/packages.x86_64"
[[ -f "$BUILD_PROFILE/packages.x86_64" && -s "$BUILD_PROFILE/packages.x86_64" ]] || { echo "empty final package list" >&2; exit 1; }
# Serial console is necessary for observable headless boot evidence in QEMU.
sed -i '/^[[:space:]]*APPEND / s/$/ console=ttyS0,115200n8/' "$BUILD_PROFILE/syslinux/archiso_sys-linux.cfg"
sed -i '/^[[:space:]]*options[[:space:]]/ s/$/ console=ttyS0,115200n8/' "$BUILD_PROFILE/efiboot/loader/entries/01-tsundereos.conf"

# Reject accidental installer/polkit regressions before constructing the image.
if find "$PROFILE/airootfs" -type f -iname 'tsundere-install*' -print -quit | grep -q .; then
  echo 'Unexpected installer or polkit customization in live root; refusing build.' >&2
  exit 1
fi
if grep -RniE 'ResultAny[[:space:]]*=[[:space:]]*"?yes|ResultActive[[:space:]]*=[[:space:]]*"?yes' "$PROFILE/airootfs"; then
  echo 'Unsafe polkit allow-all rule detected; refusing build.' >&2
  exit 1
fi

rm -rf "$OUT"/*
mkarchiso -v -w "$WORK/build" -o "$OUT" "$BUILD_PROFILE"
ISO=$(find "$OUT" -maxdepth 1 -type f -name '*.iso' -print -quit)
[[ -n "$ISO" && -s "$ISO" ]] || { echo 'mkarchiso did not produce a non-empty ISO' >&2; exit 1; }
ISO_BYTES=$(stat -c '%s' "$ISO")
printf 'ISO=%s\nISO_BYTES=%s\nISO_LIMIT_BYTES=%s\n' "$(basename "$ISO")" "$ISO_BYTES" "$MAX_ISO_BYTES" | tee "$ROOT/evidence/iso-size.txt"
(( ISO_BYTES <= MAX_ISO_BYTES )) || { echo 'ISO exceeds hard 1,500,000,000-byte limit' >&2; exit 1; }

AIROOTFS="$WORK/build/x86_64/airootfs"
[[ -d "$AIROOTFS" ]] || { echo "built airootfs not found: $AIROOTFS" >&2; exit 1; }
# Pacman reports the exact installed package database in the image, not estimates from the profile.
pacman --root "$AIROOTFS" -Q | sort > "$ROOT/evidence/packages-versions.txt"
pacman --root "$AIROOTFS" -Qi | awk '
  /^Name[[:space:]]*:/ {name=$3}
  /^Version[[:space:]]*:/ {version=$3}
  /^Installed Size[[:space:]]*:/ {size=$4; unit=$5; print name "\t" version "\t" size " " unit}
' | sort -k1,1 > "$ROOT/evidence/packages-installed-size.tsv"
[[ -s "$ROOT/evidence/packages-versions.txt" && -s "$ROOT/evidence/packages-installed-size.tsv" ]] || { echo 'Could not extract full package manifest' >&2; exit 1; }
printf 'packages=%s\n' "$(wc -l < "$ROOT/evidence/packages-versions.txt")" | tee "$ROOT/evidence/package-count.txt"
sha256sum "$ISO" | tee "$ROOT/evidence/iso.sha256"

scripts="$ROOT/scripts/test/qemu-boot.sh"
"$scripts" bios "$ISO" "$ROOT/evidence"
"$scripts" uefi "$ISO" "$ROOT/evidence"
# State plainly that these are console-idle measurements; labwc is installed but not launched.
cat > "$ROOT/evidence/ram-methodology.txt" <<'EOF'
Both firmware modes run the same ISO in QEMU TCG with 2 vCPUs and 2048 MiB configured guest RAM. A oneshot systemd service emits /proc/meminfo MemTotal, MemAvailable, MemFree, Buffers and Cached after multi-user.target. This is an idle text-console measurement, not a labwc session measurement. The service also records whether labwc was running (it is not auto-started). Values are the guest's live counters, not host estimates.
EOF
echo 'BUILD_AND_BOOT_TESTS=PASS'
