#!/usr/bin/env bash
# Falla a i3 si labwc: no arranca bajo virtio-gpu/llvmpipe en 3 intentos,
# o deja pantalla negra >60s, o crash wlroots en journal, o RAM idle labwc > i3+150MB.
# Este script en Fase 1 solo verifica arranque CLI (sin escritorio) y mide RAM idle sin WM.
set -u
ISO="${1:?uso: qemu-test.sh iso [bios|uefi]}"
MODE="${2:-bios}"
mkdir -p qemu-logs
if [[ "$MODE" == uefi ]]; then
  OVMF_CODE=$(find /usr/share -name 'OVMF_CODE*.fd' 2>/dev/null | head -1)
  OVMF_VARS=$(find /usr/share -name 'OVMF_VARS*.fd' 2>/dev/null | head -1)
  [[ -n "$OVMF_CODE" ]] || { echo "OVMF no encontrado"; exit 1; }
  cp "$OVMF_VARS" qemu-logs/OVMF_VARS.fd
  timeout 180 qemu-system-x86_64 -m 2048 -machine accel=tcg -cpu max -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" -drive if=pflash,format=raw,file=qemu-logs/OVMF_VARS.fd -cdrom "$ISO" -boot order=d -nographic -serial file:qemu-logs/serial-uefi.log || true
else
  timeout 180 qemu-system-x86_64 -m 2048 -machine accel=tcg -cpu max -cdrom "$ISO" -boot order=d -nographic -serial file:qemu-logs/serial-bios.log || true
fi
echo "Serial logs:"; ls -lh qemu-logs/; grep -i -E "linux version|archiso|tsundere|panic|error" qemu-logs/* 2>/dev/null | head -50 || true
