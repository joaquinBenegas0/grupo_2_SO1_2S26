# grupo_2_SO1_2S26

Trabajo Práctico Integrador · Sistemas Operativos 1 · 2026 · Grupo 2

## Integrantes
- Joaquín Benegas
- Nicolás Rodríguez

## Entorno
- Libro: Linux From Scratch 13.1 (edición systemd, estable)
- Anfitrión: Rocky Linux 10.2 en VirtualBox (VM grupo_2-lfs-host)
- Disco dedicado para LFS: 40 GB, ext4, montado en /mnt/lfs por UUID

## Resultado
- **Parte 1:** LFS 13.1-systemd que arranca solo desde su propio disco con GRUB 2.14, kernel 7.1.8 y systemd 261.2. Con BLFS se agregaron OpenSSH 10.6p2 como servicio en red y una sesión gráfica ligera (Xorg + Fluxbox + xterm).
- **Parte 2:** distribución especializada **EntregaLFS**: un servidor de entregas académicas por SFTP (puerto 2222, un chroot por alumno, docentes en solo lectura). Se auditaron 8 controles (6 del catálogo + 2 propios) con una herramienta propia, se aplicó hardening y se volvió a auditar: **4 PASS / 4 FAIL → 8 PASS / 0 FAIL / 0 WARN**.

## Dónde está cada cosa

| Carpeta | Contenido |
|---|---|
| `docs/` | Informe técnico, manual técnico, ficha de propósito y guía del recorrido técnico (PDF) |
| `controles/` | Fichas de los 8 controles y plan de pruebas PRU-01 a PRU-14 |
| `pruebas/` | Índice de cada prueba con su evidencia en el repo |
| `informes/` | Postura inicial y los informes de auditoría inicial y final (`.md` y `.json`) |
| `auditoria/` | Herramienta `auditar-entregalfs.sh` y scripts de relevamiento de postura y recorrido técnico |
| `config/lfs/` | Configuración del sistema LFS: kernel, GRUB (hash oculto), fstab, red, locale |
| `config/blfs-x/` | Scripts por etapas usados para compilar la sesión gráfica |
| `config/perfil/` | Servicio EntregaLFS: `sshd_entregas_config`, `entregas-sftp.service` e instalador |
| `config/hardening/` | Scripts para aplicar y revertir el hardening, drop-ins de sshd y journald, lista de SUID autorizados |
| `evidencias/parte1/` | Capturas de los capítulos 3 a 11, de BLFS y del recorrido técnico; logs de compilación de X |
| `evidencias/parte2/` | Capturas del servicio, la auditoría y el hardening; salida de la postura inicial |
| `diario.md` | Diario de trabajo |
| `ia/registro-ia.md` | Registro de uso de IA |

## Por dónde empezar
1. `docs/informe-tecnico.pdf`: qué se hizo, por qué y con qué resultado.
2. `docs/manual-tecnico.pdf`: cómo instalar, operar y verificar EntregaLFS.
3. `pruebas/README.md`: cada prueba con su evidencia.

## Seguridad del repositorio
El repositorio es público: no incluye contraseñas, claves privadas ni el hash de la contraseña de GRUB (en `config/lfs/grub.cfg` figura como `<HASH OMITIDO>`).
