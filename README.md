# TsundereOS - Fase 1
Distro Arch/archiso, linux-zen, x86-64 generico. Ver docs/DECISIONS-phase1.md y docs/package-sizes.tsv (tamanos reales Arch API).
Build: GitHub Actions (.github/workflows/build-iso.yml) -> ISO <=1.5GB medida en bytes o fallo explicito. QEMU BIOS+UEFI con log serial. Sin resultados inventados.
Instalador en ISO: /usr/local/bin/tsundere-install (confirma disco antes de borrar).
