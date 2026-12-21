# TsundereOS - Fase 0: Plan (pendiente de aprobacion)

Objetivo: ISO Arch/archiso <=1.5 GB, linux-zen, repos Arch + CachyOS v3,
gestor `tsun` sobre pacman, asistente ligera sin demonio, WM ligero,
fastfetch con logo ASCII original. Nada se da por probado hasta QEMU.

## Decision critica: CachyOS
Los repos optimizados de CachyOS (cachyos-v3/cachyos-core-v3/cachyos-extra-v3,
luego [cachyos]) van ANTES de core/extra/multilib en pacman.conf: pacman usa
el primer repo que contiene un paquete, asi que los paquetes CachyOS
reemplazan a los de Arch para x86-64-v3 (AVX/AVX2, ~2013+). En CPU sin v3
la ISO puede fallar con SIGILL. Se requiere cachyos-keyring/mirrorlists
oficiales y SigLevel estricto, verificados en el build, no inventados.

## Escritorio propuesto
labwc (Wayland/wlroots) + foot + waybar minimo. Alternativa i3 si labwc
da problemas en QEMU. XFCE/GNOME descartados por tamano/RAM.

## Presupuesto (estimacion a verificar con du/pacman -Si en Fase 1)
| Componente | Instalado est. | En ISO (xz) est. |
|---|---|---|
| kernel linux-zen + modulos (sin headers) | ~180 MB | ~90 MB |
| base + systemd + utilidades | ~650 MB | ~300 MB |
| firmware recortado (subpaquetes seleccionados) | ~200 MB | ~170 MB |
| red/audio/drivers (NetworkManager, iwd, PipeWire) | ~200 MB | ~95 MB |
| labwc/foot/waybar/apps minimas | ~250 MB | ~120 MB |
| tsun + asistente + fastfetch | ~30 MB | ~10 MB |
| grub/EFI/utilidades disco | ~80 MB | ~40 MB |
| Total | ~1.6 GB | ~825 MB (objetivo <1.5 GB) |
Recortes: sin man-pages/info completos, locales solo en_US/es_MX,
sin headers de kernel, firmware completo NO (explotaria el presupuesto;
se eligen subpaquetes y se documenta que hardware queda fuera),
sin archinstall (instalador propio con pacstrap).

## Paquetes base (Fase 1-2)
base linux-zen linux-firmware(subpaq.) grub efibootmgr dosfstools e2fsprogs
sudo nano vim networkmanager iwd pipewire wireplumber alsa-utils
mesa xf86? (Wayland: mesa vulkan drivers minimos) fastfetch sudo
+ cachyos-keyring cachyos-mirrorlist (via repo/archiso bootstrap)

## tsun
Wrapper bash sobre pacman: install/remove/update/search/info/list/clean.
Confirma antes de mutar (salvo --yes), nunca oculta stderr ni el exit code,
personalidad solo en lineas prefijo. Errores de pacman se muestran tal cual.

## Asistente `tsundere`
Script bash sin demonio ni red: status, disk, mem, top, clean-cache,
doctor (servicios fallidos, journal, lock de pacman, espacio, DNS).
Desactivar: TSUNDERE_OFF=1, quitar alias, o borrar el script. Sin telemetria.

## Fases verificables
0 Este plan -> aprobacion
1 Perfil archiso minimo que arranque en QEMU (BIOS+UEFI), medir tamano
2 Base + red + repos CachyOS con firma verificada, pacman -Syu funciona
3 tsun + asistente probados en la ISO
4 labwc/foot/fastfetch/logo, medir RAM en idle QEMU
5 Instalador por pacstrap en disco virtual, ISO final <=1.5 GB verificada

Reconstruir: ./build.sh (mkarchiso) + ./scripts/measure.sh
