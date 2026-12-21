# TsundereOS — Fase 1 en desarrollo

Estado: **no se ha construido ni verificado ninguna ISO**. El primer intento de GitHub Actions falló durante la construcción y no se ejecutaron las pruebas QEMU. El perfil y los scripts son borradores, no una distribución instalable.

El instalador preliminar y una regla insegura de polkit se retiraron; no usar commits anteriores para instalar. El workflow inicial se deshabilitó hasta corregir el build y las comprobaciones de arranque.

Base aprobada: Arch x86-64 genérico, linux-zen, labwc, iwd con systemd-networkd/resolved; CachyOS v3 se evaluará como variante posterior. Las cifras en docs/package-sizes.tsv son metadatos parciales de paquetes individuales, no un manifiesto de lo instalado ni un tamaño de ISO.
