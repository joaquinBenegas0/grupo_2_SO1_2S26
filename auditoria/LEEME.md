# auditar-entregalfs

Herramienta de auditoria de EntregaLFS (grupo 2, SO1 2026). Alcance: solo el LFS del grupo.
Solo lee: no modifica ninguna configuracion. El hardening se aplica con scripts separados.

## Uso (como root)

    bash auditar-entregalfs.sh -e inicial
    bash auditar-entregalfs.sh -e final

Opciones: `-o DIR` (por defecto /var/log/entregalfs-auditoria), `-e ETIQUETA`.
Genera `auditoria-<etiqueta>-<fecha>.md` (legible) y `.json` (para comparar).

## Controles

| ID | Control | PASS cuando |
| --- | --- | --- |
| CAT-SSH-01 | Root sin acceso remoto directo | PermitRootLogin=no en las dos instancias de sshd |
| CAT-SSH-03 | Acceso remoto limitado | puerto 22 con AllowUsers/AllowGroups, MaxAuthTries<=4, LoginGraceTime<=60, ClientAliveInterval 1-900, ClientAliveCountMax<=3, AllowTcpForwarding=no |
| CAT-IDN-03 | Cuentas de servicio no interactivas | toda cuenta UID<1000 (y nobody), salvo root, con shell nologin/false y sin hash utilizable |
| CAT-PER-03 | Inventario SUID/SGID | todo SUID/SGID figura en /etc/entregalfs/suid-autorizados.txt con el modo indicado |
| CAT-ARR-01 | Gestor de arranque protegido | grub.cfg con superusers y password_pbkdf2, root:root y sin permisos para grupo/otros |
| CAT-LOG-01 | Registro persistente | journald guarda en disco y hay al menos 2 arranques consultables |
| PROP-ENT-01 | Aislamiento de estudiantes | cada miembro de estudiantes: shell nologin; en sshd -T -C: ForceCommand internal-sftp, ChrootDirectory, PermitTTY no |
| PROP-ENT-02 | Permisos del area de entregas | /srv/entregas y cada chroot root sin escritura de grupo/otros; subidas/ del alumno, grupo docentes, sin permisos para otros |

WARN = no se pudo concluir (sin root, sin sshd, archivo ilegible, un solo arranque). Nunca cuenta como cumplimiento.
