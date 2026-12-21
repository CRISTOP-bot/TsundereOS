# TsundereOS — approved Phase 1 plan

Approved choices: generic x86-64 Arch Linux base, `linux-zen`, `labwc`, and one networking route: iwd + systemd-networkd/resolved. No CachyOS v3 repository in Phase 1; assess it later as a separate variant. Build and downloads belong on GitHub Actions.

Phase 1 acceptance requires a reproducible archiso profile, exact installed package/version/size manifest and build logs, ISO bytes at or under 1,500,000,000, QEMU BIOS and UEFI userspace boot with serial login-prompt evidence, and actual idle RAM counters with method clearly stated. Console-only testing is not a desktop test; labwc must be assessed separately. A CI failure is a failure, never swallowed. The installer is deferred until its disk safety and BIOS/UEFI/user/locale/fstab/keyring/bootloader behavior is implemented and tested only on virtual disks. The removed unsafe installer and polkit allow-all rule must not return.

No boot, size or memory results are asserted by this plan; refer to a specific Actions run and its evidence artifact for measurements.
