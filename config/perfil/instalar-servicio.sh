#!/bin/bash
# EntregaLFS - instala el servicio principal del perfil. Ejecutar como root en el LFS booteado.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd)
NOLOGIN=$(command -v nologin || echo /usr/sbin/nologin)
ESTUDIANTES="alumno01 alumno02 alumno03"
DOCENTES="docente01"

echo "== Grupos"
getent group estudiantes >/dev/null || groupadd estudiantes
getent group docentes    >/dev/null || groupadd docentes

echo "== Cuentas (shell $NOLOGIN, sin directorio home interactivo)"
for u in $ESTUDIANTES; do
  id "$u" >/dev/null 2>&1 || useradd -g estudiantes -d /subidas -M -s "$NOLOGIN" -c "Estudiante EntregaLFS" "$u"
done
for u in $DOCENTES; do
  id "$u" >/dev/null 2>&1 || useradd -g docentes -d / -M -s "$NOLOGIN" -c "Docente EntregaLFS" "$u"
done

echo "== Area de entregas"
install -d -o root -g root -m 755 /srv /srv/entregas
for u in $ESTUDIANTES; do
  install -d -o root -g root  -m 755  /srv/entregas/$u
  install -d -o $u   -g docentes -m 2750 /srv/entregas/$u/subidas
done

echo "== Configuracion y unidad"
install -m 600 -o root -g root "$AQUI/sshd_entregas_config" /etc/ssh/sshd_entregas_config
install -m 644 -o root -g root "$AQUI/entregas-sftp.service" /etc/systemd/system/entregas-sftp.service
sshd -t -f /etc/ssh/sshd_entregas_config && echo "configuracion valida"
systemctl daemon-reload
systemctl enable --now entregas-sftp.service

echo
echo "== Listo. Falta poner contrasena a cada cuenta:"
for u in $ESTUDIANTES $DOCENTES; do echo "   passwd $u"; done
echo
systemctl --no-pager status entregas-sftp.service | head -6
ss -tlnp | grep -E ':22 |:2222 '
