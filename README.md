# TsundereOS — Phase 1 (build/test in progress)

The repo is **not yet a released or installable distribution**. Phase 1 builds a generic x86-64 Arch Linux live ISO from Arch's official `archiso` releng profile, with `linux-zen`, labwc and the approved networking stack (iwd + systemd-networkd/resolved). CachyOS v3 is explicitly deferred. There is no installer: it was removed rather than risk writing to a user's disk.

## CI proof gate

GitHub Actions builds on Arch Linux, merges TsundereOS packages into the official releng package set, checks ISO size against the strict 1,500,000,000-byte limit, records every installed package/version and installed size from the built image's pacman database, and tests BIOS and UEFI boots in QEMU. Boot checks require serial userspace, idle memory counters and an observed serial login prompt; QEMU hangs, exits and missing markers fail CI. Artifacts include the ISO and evidence (logs, manifests, hash and per-firmware console captures), including on a failed run where available.

A successful CI run is necessary but not sufficient for a usable desktop. The measured RAM evidence is **idle text console**, with QEMU configured for 2048 MiB; it is not a labwc-session measurement. labwc is installed but intentionally not auto-started and has not yet been visually verified. The phase is not complete until both QEMU firmware tests pass and actual labwc behavior is separately assessed. No ISO or RAM value is claimed here before CI reports it.

## Rebuild locally

On an Arch Linux host with the `archiso`, `qemu-system-x86`, and `edk2-ovmf` packages installed, run:

```sh
bash scripts/build-ci.sh
```

The CI workflow uses an Arch Linux container and does not publish a release. Review the generated `evidence/` output for measured values and the result of each test.

## Phase 1 design

- Arch x86-64, official Arch package repositories, `linux-zen`; generic CPU.
- `labwc` Wayland compositor, available to launch manually. No automatic graphical login or claim of desktop validation.
- Wired networking via systemd-networkd and DNS via systemd-resolved; wireless via iwd. No NetworkManager.
- No CachyOS repository in this base profile; revisit v3 as a separate later variant after compatibility analysis.
- Installer, `tsun`, assistant and visual branding are out of scope for the current bootable-base gate. Installer work must separately meet safe target confirmation, source/mounted-disk exclusion, BIOS/UEFI, locale, user, fstab, keyring and bootloader requirements, tested only on disposable QEMU disks.
