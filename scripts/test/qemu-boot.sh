#!/usr/bin/env bash
set -Eeuo pipefail
mode=${1:?usage: qemu-boot.sh bios|uefi image.iso evidence-dir}
iso=${2:?missing ISO}
out=${3:?missing evidence dir}
mkdir -p "$out"
[[ -s "$iso" ]] || { echo "ISO missing or empty: $iso" >&2; exit 1; }
case "$mode" in
  bios) firmware=();;
  uefi)
    firmware_path=/usr/share/OVMF/OVMF_CODE.fd
    [[ -r "$firmware_path" ]] || firmware_path=/usr/share/edk2/x64/OVMF_CODE.4m.fd
    [[ -r "$firmware_path" ]] || { echo 'OVMF firmware not installed' >&2; exit 1; }
    firmware=(-drive "if=pflash,format=raw,readonly=on,file=$firmware_path");;
  *) echo "Unknown firmware mode: $mode" >&2; exit 2;;
esac
log="$out/qemu-$mode.log"
stderr_log="$out/qemu-$mode.stderr.log"
rm -f "$log" "$stderr_log"
# Adjuntar la ISO como CD IDE explicito: el hook archiso busca /dev/sr* por label y con -cdrom
# en q35 el dispositivo puede quedar detras de otro bus y udev no lo expone a tiempo en TCG.
qemu-system-x86_64 \
  -machine q35,accel=tcg -cpu max -m 2048 -smp 2 \
  "${firmware[@]}" -drive file="$iso",format=raw,if=ide,index=2,media=cdrom,readonly=on -boot order=d -display none -no-reboot \
  -chardev file,id=serial0,path="$log" -serial chardev:serial0 \
  -monitor none -no-shutdown -device isa-debug-exit,iobase=0xf4,iosize=0x04 \
  >"$stderr_log" 2>&1 &
pid=$!
cleanup() { kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; }
trap cleanup EXIT
for _ in $(seq 1 720); do
  if grep -q 'TSUNDERE_BOOT_EVIDENCE=userspace-ready' "$log" 2>/dev/null; then break; fi
  if grep -q 'device did not show up' "$log" 2>/dev/null; then
    echo "archiso hook could not find boot device (mode=$mode)" >&2
    cat "$log" >&2 || true; cat "$stderr_log" >&2 || true; exit 1
  fi
  if ! kill -0 "$pid" 2>/dev/null; then
    echo "QEMU exited before reaching the evidence service (mode=$mode)" >&2
    cat "$stderr_log" >&2 || true; cat "$log" >&2 || true; exit 1
  fi
  sleep 0.5
done
if ! grep -q 'TSUNDERE_BOOT_EVIDENCE=userspace-ready' "$log"; then
  echo "Timed out waiting for userspace evidence (mode=$mode)" >&2
  cat "$stderr_log" >&2 || true; cat "$log" >&2 || true; exit 1
fi
cat "$log"
grep -Eq 'TSUNDERE_RAM_METHOD=' "$log" || { echo 'RAM measurement methodology marker missing' >&2; exit 1; }
grep -Eqi 'login:' "$log" || { echo 'No serial login prompt observed; boot cannot be called usable' >&2; exit 1; }
grep -Eq 'TSUNDERE_MemTotal:' "$log" || { echo 'Guest MemTotal missing' >&2; exit 1; }
grep -Eq 'TSUNDERE_MemAvailable:' "$log" || { echo 'Guest MemAvailable missing' >&2; exit 1; }
printf 'QEMU_%s_BOOT_EVIDENCE=PASS\n' "${mode^^}"
printf '%s\n' "$log" > "$out/qemu-$mode-evidence-path.txt"
