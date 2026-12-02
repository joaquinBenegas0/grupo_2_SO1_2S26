# Auditoria EntregaLFS - inicial

- Herramienta: auditar-entregalfs v1.0.0
- Fecha y hora: 2026-11-29 21:14:26 -0300
- Host: grupo2-lfs - 7.1.8
- Ejecutada por: root

| PASS | FAIL | WARN |
| --- | --- | --- |
| 4 | 4 | 0 |

| ID | Estado | Control | Evidencia | Explicacion |
| --- | --- | --- | --- | --- |
| CAT-SSH-01 | FAIL | Root sin acceso remoto directo | puerto 22: PermitRootLogin=prohibit-password; puerto 2222: PermitRootLogin=no | Se espera PermitRootLogin=no en todas las instancias; prohibit-password todavia permite root con clave publica. |
| CAT-SSH-03 | FAIL | Acceso remoto limitado (SSH de administracion) | AllowUsers=[] AllowGroups=[] MaxAuthTries=6 LoginGraceTime=120 ClientAliveInterval=0 ClientAliveCountMax=3 AllowTcpForwarding=yes | Incumple: sin AllowUsers/AllowGroups;MaxAuthTries=6 (>4);LoginGraceTime=120 (>60);ClientAliveInterval=0 (debe ser 1-900);AllowTcpForwarding=yes. |
| CAT-IDN-03 | PASS | Cuentas de servicio no interactivas | 14 cuentas de sistema (UID<1000 y nobody, sin root) revisadas | Ninguna tiene shell de login ni contrasena utilizable. |
| CAT-PER-03 | FAIL | Inventario SUID/SGID | 18 binarios SUID/SGID; no existe la lista justificada /etc/entregalfs/suid-autorizados.txt | Sin lista autorizada no hay justificacion para ningun binario SUID/SGID. |
| CAT-ARR-01 | FAIL | Gestor de arranque protegido | grub.cfg 644 root:root; superusers=0; password_pbkdf2=0 | Incumple: sin superusers;sin password_pbkdf2;permisos 644 (se espera 600). |
| CAT-LOG-01 | PASS | Registro persistente | Storage=auto; /var/log/journal existe; arranques registrados=9 | Persistente de hecho (Storage=auto con /var/log/journal) y hay arranques anteriores consultables. |
| PROP-ENT-01 | PASS | Aislamiento de estudiantes en el servicio de entregas | estudiantes: alumno01,alumno02,alumno03; ForceCommand y ChrootDirectory verificados con sshd -T -C | Cada estudiante tiene shell nologin y queda limitado a internal-sftp dentro de su chroot, sin TTY. |
| PROP-ENT-02 | PASS | Permisos del area de entregas | drwxr-xr-x root:root /srv/entregas;drwxr-s--- alumno01:docentes /srv/entregas/alumno01/subidas;drwxr-s--- alumno02:docentes /srv/entregas/alumno02/subidas;drwxr-s--- alumno03:docentes /srv/entregas/alumno03/subidas; | Chroots de root sin escritura; cada subidas/ es del estudiante, lectura para docentes y nada para otros. |
