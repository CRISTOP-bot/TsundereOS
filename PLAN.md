# TsundereOS — plan aprobado, Fase 1 en desarrollo

Base Arch x86-64 genérica con linux-zen. CachyOS v3 será una variante posterior, tras construir y medir la base. Red: iwd y systemd-networkd/resolved, sin NetworkManager. Entorno propuesto: labwc. La estimación anterior de 825 MB no es una medición ni una promesa.

Fase 1 debe entregar perfil archiso, lista completa de paquetes realmente instalados con tamaños y versiones, log de build, ISO medida en bytes, evidencia QEMU BIOS y UEFI y RAM idle. Ninguna de estas pruebas ha sido completada. El instalador debe ser seguro, configurar BIOS y UEFI y probarse solo en un disco virtual; aún no existe una implementación validada.

No sustituir labwc por i3 sin identificar y reproducir el fallo concreto y evaluar implicaciones de X11. El workflow y los archivos actuales son prototipos no validados.
