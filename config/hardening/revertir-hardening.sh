#!/bin/bash
# revertir-hardening.sh - EntregaLFS: deshace aplicar-hardening.sh usando los respaldos
# Uso (root):  revertir-hardening.sh [CONTROL ...]   (sin argumentos: todos)
set -euo pipefail
PATH=/usr/sbin:/usr/bin:/sbin:/bin
RESP=${RESP:-/var/backups/entregalfs-hardening}
SSHD_DIR=${SSHD_DIR:-/etc/ssh}
GRUB_CFG=${GRUB_CFG:-/boot/grub/grub.cfg}
LISTA_SUID=${LISTA_SUID:-/etc/entregalfs/suid-autorizados.txt}
[ "$(id -u)" -eq 0 ] || { echo "Ejecutar como root"; exit 1; }
recargar_sshd() { sshd -t -f "$SSHD_DIR/sshd_config" && { systemctl reload sshd 2>/dev/null || systemctl restart sshd; }; }

r_ssh01() { echo "== revertir CAT-SSH-01"; rm -f "$SSHD_DIR/sshd_config.d/10-ssh01-root.conf"; recargar_sshd; }
r_ssh03() { echo "== revertir CAT-SSH-03"; rm -f "$SSHD_DIR/sshd_config.d/20-ssh03-limites.conf"; recargar_sshd
            echo "   (el grupo admins se conserva; borrarlo con: groupdel admins)"; }
r_per03() { echo "== revertir CAT-PER-03"
            [ -f "$RESP/suid-modos.orig" ] || { echo "   sin respaldo de modos"; return; }
            while read -r m f; do [ -e "$f" ] && chmod "$m" "$f" && echo "   $m $f"; done < "$RESP/suid-modos.orig"
            rm -f "$LISTA_SUID"; }
r_arr01() { echo "== revertir CAT-ARR-01"
            [ -f "$RESP/grub.cfg.orig" ] && cp -a "$RESP/grub.cfg.orig" "$GRUB_CFG" && echo "   grub.cfg restaurado" || echo "   sin respaldo"; }
r_log01() { echo "== revertir CAT-LOG-01"; rm -f /etc/systemd/journald.conf.d/10-log01-persistente.conf; systemctl restart systemd-journald; }

TODOS="CAT-LOG-01 CAT-ARR-01 CAT-PER-03 CAT-SSH-03 CAT-SSH-01"
for c in ${@:-$TODOS}; do
  case $c in
    CAT-SSH-01) r_ssh01 ;; CAT-SSH-03) r_ssh03 ;; CAT-PER-03) r_per03 ;;
    CAT-ARR-01) r_arr01 ;; CAT-LOG-01) r_log01 ;;
    *) echo "Control desconocido: $c"; exit 1 ;;
  esac
done
echo "Reversion terminada."
