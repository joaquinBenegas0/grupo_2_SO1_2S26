#!/bin/bash
# =============================================================================
# aplicar-hardening.sh - EntregaLFS (grupo 2, SO1 2026)
# Corrige los controles en FAIL de la auditoria inicial. Guarda copias para revertir.
# Uso (root):  aplicar-hardening.sh [CONTROL ...]
#   sin argumentos aplica todos: CAT-SSH-01 CAT-SSH-03 CAT-PER-03 CAT-ARR-01 CAT-LOG-01
# Revertir:    revertir-hardening.sh [CONTROL ...]
# =============================================================================
set -euo pipefail
PATH=/usr/sbin:/usr/bin:/sbin:/bin
RESP=${RESP:-/var/backups/entregalfs-hardening}
SSHD_DIR=${SSHD_DIR:-/etc/ssh}
GRUB_CFG=${GRUB_CFG:-/boot/grub/grub.cfg}
LISTA_SUID=${LISTA_SUID:-/etc/entregalfs/suid-autorizados.txt}
ADMIN_USER=${ADMIN_USER:-joaquin}
[ "$(id -u)" -eq 0 ] || { echo "Ejecutar como root"; exit 1; }
mkdir -p "$RESP"; chmod 700 "$RESP"
respaldar() { [ -e "$RESP/$(basename "$1").orig" ] || cp -a "$1" "$RESP/$(basename "$1").orig"; }

asegurar_include() {   # sshd usa el PRIMER valor: el Include tiene que ir al principio
  respaldar "$SSHD_DIR/sshd_config"
  mkdir -p "$SSHD_DIR/sshd_config.d"
  if ! grep -qE '^\s*Include\s+.*sshd_config\.d' "$SSHD_DIR/sshd_config"; then
    sed -i "1i Include $SSHD_DIR/sshd_config.d/*.conf" "$SSHD_DIR/sshd_config"
  fi
}
recargar_sshd() {
  sshd -t -f "$SSHD_DIR/sshd_config" || { echo "ERROR: configuracion invalida, no se recarga"; exit 1; }
  systemctl reload sshd 2>/dev/null || systemctl restart sshd
}

h_ssh01() {
  echo "== CAT-SSH-01: PermitRootLogin no en el puerto 22"
  asegurar_include
  echo "PermitRootLogin no" > "$SSHD_DIR/sshd_config.d/10-ssh01-root.conf"
  recargar_sshd
}

h_ssh03() {
  echo "== CAT-SSH-03: acceso de administracion limitado al grupo admins"
  getent group admins >/dev/null || groupadd admins
  id -nG "$ADMIN_USER" | grep -qw admins || usermod -aG admins "$ADMIN_USER"
  asegurar_include
  cat > "$SSHD_DIR/sshd_config.d/20-ssh03-limites.conf" <<EOC
AllowGroups admins
MaxAuthTries 4
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
AllowTcpForwarding no
EOC
  recargar_sshd
  echo "   miembros de admins: $(getent group admins | cut -d: -f4)"
}

h_per03() {
  echo "== CAT-PER-03: quitar SUID/SGID innecesarios y crear la lista justificada"
  local quitar="/usr/bin/chsh /usr/bin/chfn /usr/bin/chage /usr/bin/gpasswd /usr/bin/newgrp \
    /usr/bin/newuidmap /usr/bin/newgidmap /usr/bin/ping /usr/bin/ping6 /usr/bin/traceroute \
    /usr/bin/wall /usr/libexec/ssh-keysign" f
  [ -e "$RESP/suid-modos.orig" ] || find / -xdev -type f \( -perm -4000 -o -perm -2000 \) \
      -exec stat -c '%a %n' {} \; 2>/dev/null > "$RESP/suid-modos.orig"
  for f in $quitar; do [ -e "$f" ] && chmod ug-s "$f" && echo "   sin SUID/SGID: $f"; done
  mkdir -p "$(dirname "$LISTA_SUID")"
  cat > "$LISTA_SUID" <<'EOL'
# EntregaLFS - binarios SUID/SGID autorizados: ruta  modo  justificacion
/usr/bin/su 4755 escalada del administrador (grupo admins)
/usr/bin/passwd 4755 cada usuario cambia su propia contrasena
/usr/bin/mount 4755 montajes de util-linux (montajes de usuario en fstab)
/usr/bin/umount 4755 complemento de mount
/usr/bin/Xorg 4755 sesion grafica obligatoria (sec. 9): sin PAM, logind no cede el video a un usuario comun
/usr/libexec/dbus-daemon-launch-helper 4110 activacion de servicios de D-Bus (solo grupo messagebus)
EOL
  chmod 644 "$LISTA_SUID"
  echo "   lista: $LISTA_SUID"
}

h_arr01() {
  echo "== CAT-ARR-01: contrasena de GRUB y grub.cfg protegido"
  respaldar "$GRUB_CFG"
  if grep -qE '^\s*set\s+superusers=' "$GRUB_CFG"; then echo "   ya tiene superusers, sin cambios"; else
    local p1 p2 hash
    read -rsp "   Nueva contrasena de GRUB (usuario admin): " p1; echo
    read -rsp "   Repetir: " p2; echo
    [ -n "$p1" ] && [ "$p1" = "$p2" ] || { echo "   no coinciden; no se cambia nada"; exit 1; }
    hash=$(printf '%s\n%s\n' "$p1" "$p1" | grub-mkpasswd-pbkdf2 | awk '/grub.pbkdf2/{print $NF}')
    [ -n "$hash" ] || { echo "   ERROR: grub-mkpasswd-pbkdf2 no devolvio hash"; exit 1; }
    sed -i "/^set timeout/a set superusers=\"admin\"\npassword_pbkdf2 admin $hash" "$GRUB_CFG"
    sed -i 's/^menuentry \("[^"]*"\) {/menuentry \1 --unrestricted {/' "$GRUB_CFG"
  fi
  chown root:root "$GRUB_CFG"; chmod 600 "$GRUB_CFG"
  echo "   arrancar sigue sin contrasena (--unrestricted); editar la entrada o abrir la consola la pide"
}

h_log01() {
  echo "== CAT-LOG-01: Storage=persistent explicito"
  mkdir -p /etc/systemd/journald.conf.d
  printf '[Journal]\nStorage=persistent\n' > /etc/systemd/journald.conf.d/10-log01-persistente.conf
  systemctl restart systemd-journald
}

TODOS="CAT-SSH-01 CAT-SSH-03 CAT-PER-03 CAT-ARR-01 CAT-LOG-01"
for c in ${@:-$TODOS}; do
  case $c in
    CAT-SSH-01) h_ssh01 ;; CAT-SSH-03) h_ssh03 ;; CAT-PER-03) h_per03 ;;
    CAT-ARR-01) h_arr01 ;; CAT-LOG-01) h_log01 ;;
    *) echo "Control desconocido: $c"; exit 1 ;;
  esac
done
echo; echo "Hardening aplicado. Respaldos en $RESP. Verificar con: auditar-entregalfs.sh -e final"
