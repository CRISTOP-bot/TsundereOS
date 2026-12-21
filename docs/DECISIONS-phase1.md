# Decisiones Fase 1 (no promesas, a medir en CI/QEMU)
## Red: iwd + systemd-networkd/resolved (NO NetworkManager)
- iwd: 2,315,934 B instalados / 628,288 B comprimidos (Arch API, ver package-sizes.tsv)
- NetworkManager: 18,973,568 B / 4,231,256 B
- networkd+resolved ya vienen en systemd (42,978,566 B, ya en base). Ahorro ~16.6 MB instalados y menos demonios. Nada de ambos a la vez.
## Navegador: NO en Fase 1
- firefox: 323,105,261 B inst / 92,785,856 B comp
- chromium: 468,513,174 B inst / 151,726,205 B comp
Sin navegador la ISO tiene margen. Se instalara luego con tsun si se aprueba.
## Gestor de archivos: pcmanfm-qt (3,157,146 B) en vez de thunar (10,117,992 B) por tamano; nnn incluido como fallback ligero (419,264 B).
## Portal/polkit/xwayland: incluidos xdg-desktop-portal (1,931,593 B), portal-wlr (129,223 B), polkit (2,096,951 B), lxqt-policykit (94,218 B). xwayland va en packages.x86_64; su tamano real se mide en el manifiesto del CI (pacman -Si / du en rootfs), no se estima aqui.
## Criterio concreto labwc -> i3 (fallo en QEMU)
Cambiar a i3 si CUALQUIERA ocurre en BIOS o UEFI tras 3 intentos con -cpu max:
1. labwc no llega a escritorio en 60 s (pantalla negra / login loop)
2. crash wlroots en journal (segfault en labwc/wlroots/llvmpipe)
3. virtio-gpu sin aceleracion deja foot/waybar inutilizables (input lag > alias, sin cursor)
4. RAM idle con labwc+waybar+mako > RAM idle con i3+polybar equivalente + 150 MB
Si no, labwc se queda. Cambiar a X11 implica rehacer portal, seatd/logind, xwayland fuera, atajos.
## CachyOS v3: variante posterior. Fase 1 = generico x86-64, -cpu max en QEMU solo para v3 futuro.
