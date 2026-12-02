# Plan de pruebas: índice de evidencias

El detalle de cada prueba (objetivo, pasos y resultado esperado) está en `controles/fichas-y-plan-de-pruebas.pdf`. Esta tabla indica dónde está la evidencia de cada una dentro del repositorio.

| ID | Prueba | Resultado | Evidencia |
|---|---|---|---|
| PRU-01 | Arranque independiente y systemd como PID 1 | Cumple | `evidencias/parte1/cap11-primer-login.png`, `evidencias/parte1/cap11-systemctl-failed.png`, `evidencias/parte1/recorrido-tecnico.txt` |
| PRU-02 | Servicio en red después de reiniciar | Cumple | `evidencias/parte1/blfs-openssh-06-login-ssh-status.png`, `evidencias/parte1/recorrido-02-puerto-proceso-unidad.png` |
| PRU-03 | Sesión gráfica ligera | Cumple | `evidencias/parte1/blfs-x-09-fluxbox.png`, `evidencias/parte1/blfs-x-10-xterm-glxinfo-free.png`, `evidencias/parte1/blfs-x-11-consumo-procesos.png` |
| PRU-04 | Servicio principal (entrega por SFTP) | Cumple | `evidencias/parte2/perfil-01-alumno-sube-chroot.png` |
| PRU-05 | CAT-SSH-01 | FAIL → PASS | `informes/auditoria-inicial-20261129-211438.md`, `informes/auditoria-final-20261129-212429.md` |
| PRU-06 | CAT-SSH-03 y rechazo en el puerto 22 | FAIL → PASS | informes de auditoría, `evidencias/parte2/hardening-02-admin-entra-alumno-rechazado.png`, `evidencias/parte2/hardening-03-journal-rechazo.png`, `evidencias/parte2/perfil-07-journal-rechazos.png` |
| PRU-07 | CAT-IDN-03 | PASS → PASS | informes de auditoría |
| PRU-08 | CAT-PER-03 | FAIL → FAIL → PASS (modo de dbus corregido en la lista) | los cuatro informes, `evidencias/parte2/auditoria-03-final-intento-7pass.png` |
| PRU-09 | CAT-ARR-01 | FAIL → PASS | informes de auditoría, `config/lfs/grub.cfg` |
| PRU-10 | CAT-LOG-01 | PASS → PASS | informes de auditoría |
| PRU-11 | PROP-ENT-01 (sin shell, chroot) | PASS | informes, `evidencias/parte2/perfil-02-alumno-sin-shell.png`, `evidencias/parte2/perfil-06-rechazo-shell-2222-y-allowgroups-22.png`, `evidencias/parte2/perfil-08-aislamiento-entre-alumnos.png` |
| PRU-12 | PROP-ENT-02 (docente lee, no escribe) | PASS | informes, `evidencias/parte2/perfil-03-docente-lee.png`, `evidencias/parte2/perfil-04-docente-no-escribe.png` |
| PRU-13 | El hardening no rompió el servicio | Cumple | `evidencias/parte2/hardening-02-admin-entra-alumno-rechazado.png`, `evidencias/parte2/hardening-04-servicio-sigue-funcionando.png` |
| PRU-14 | Repetir la auditoría | 4/4/0 → 8/0/0 | `informes/`, `evidencias/parte2/auditoria-01-inicial-4pass-4fail.png`, `evidencias/parte2/auditoria-04-final-8pass.png` |

Prueba adicional: con el hardening revertido la auditoría vuelve a 4 PASS / 4 FAIL (`evidencias/parte2/hardening-05-revertir.png`, `evidencias/parte2/hardening-06-auditoria-revertido-4fail.png`). Esto muestra que los controles los cumple el hardening y no el estado de base. Para el desafío en vivo se conserva el snapshot `15-antes-de-auditoria`.
