#!/bin/bash
# EntregaLFS - relevamiento de la postura inicial (solo lectura: no modifica nada)
# Uso (root): bash relevar-postura.sh   ->  /root/postura-inicial-AAAAMMDD-HHMM.txt
PATH=/usr/sbin:/usr/bin:/sbin:/bin
OUT=/root/postura-inicial-$(date +%Y%m%d-%H%M).txt
sec(){ printf '\n===== %s =====\n' "$1"; }
run(){ printf '$ %s\n' "$*"; eval "$@" 2>&1; echo; }
{
echo "EntregaLFS - postura inicial"
echo "Fecha: $(date '+%F %T %z')   Host: $(hostname)   Usuario: $(id -un)"

sec "SISTEMA Y KERNEL"
run cat /etc/os-release
run uname -a
run cat /proc/cmdline
run ps -p 1 -o pid,comm

sec "IDENTIDAD"
run "awk -F: '\$3==0{print \$1\" UID=0\"}' /etc/passwd"
run "awk -F: '(\$2==\"\"){print \$1\" CONTRASENA VACIA\"}' /etc/shadow"
run "awk -F: '{print \$1, \$3, \$7}' /etc/passwd"
run "awk -F: '{s=substr(\$2,1,3); if(\$2==\"\")s=\"VACIA\"; else if(\$2~/^[!*]/)s=\"bloqueada\"; else s=\"hash \" s; print \$1, s}' /etc/shadow"
run getent group wheel sudo estudiantes docentes
run "ls -l /usr/bin/su /usr/bin/sudo 2>&1"

sec "PERMISOS DE ARCHIVOS DE IDENTIDAD"
run ls -l /etc/passwd /etc/group /etc/shadow /etc/gshadow

sec "SSH ADMINISTRACION (puerto 22) - configuracion efectiva"
run "sshd -T -f /etc/ssh/sshd_config | grep -Ei '^(port|listenaddress|permitrootlogin|passwordauthentication|permitemptypasswords|pubkeyauthentication|allowusers|allowgroups|maxauthtries|logingracetime|clientaliveinterval|clientalivecountmax|maxsessions|x11forwarding|allowtcpforwarding|loglevel)'"
sec "SSH ENTREGAS (puerto 2222) - configuracion efectiva para alumno01"
run "sshd -T -f /etc/ssh/sshd_entregas_config -C user=alumno01,host=x,addr=192.168.56.1 | grep -Ei '^(port|permitrootlogin|passwordauthentication|permitemptypasswords|allowgroups|chrootdirectory|forcecommand|permittty|allowtcpforwarding|maxauthtries|logingracetime|loglevel)'"

sec "RED"
run ss -tulpn
run "ip -4 addr"
run "for p in net.ipv4.ip_forward net.ipv4.conf.all.accept_redirects net.ipv4.conf.all.send_redirects net.ipv4.conf.all.accept_source_route net.ipv4.conf.all.rp_filter net.ipv4.tcp_syncookies net.ipv4.icmp_echo_ignore_broadcasts; do echo \"\$p = \$(sysctl -n \$p)\"; done"
run "command -v nft iptables firewalld ufw || echo 'sin herramientas de firewall instaladas'"

sec "KERNEL - protecciones"
run "for p in kernel.randomize_va_space kernel.kptr_restrict kernel.dmesg_restrict fs.protected_symlinks fs.protected_hardlinks fs.protected_fifos fs.protected_regular fs.suid_dumpable kernel.yama.ptrace_scope; do echo \"\$p = \$(sysctl -n \$p 2>&1)\"; done"
run "ls /etc/sysctl.d/ /etc/sysctl.conf 2>&1"

sec "SERVICIOS"
run systemctl list-units --type=service --state=running --no-pager --no-legend
run systemctl list-unit-files --state=enabled --no-pager --no-legend
run systemctl --failed --no-pager --no-legend

sec "SUID / SGID"
run "find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -exec ls -l {} \; 2>/dev/null"

sec "ESCRITURA GLOBAL"
run "find / -xdev -type d -perm -0002 -exec ls -ld {} \; 2>/dev/null | head -40"
run "find / -xdev -type f -perm -0002 -exec ls -l {} \; 2>/dev/null | head -40"
run ls -ld /tmp /var/tmp /sources

sec "ARRANQUE (GRUB)"
run ls -l /boot/grub/grub.cfg
run "grep -nE 'password|superusers|menuentry|linux ' /boot/grub/grub.cfg"

sec "REGISTROS (journald)"
run "ls -ld /var/log/journal 2>&1"
run "grep -v '^#' /etc/systemd/journald.conf | grep -v '^\$'; ls /etc/systemd/journald.conf.d 2>&1"
run journalctl --list-boots --no-pager
run journalctl --disk-usage
run "journalctl -u sshd -u entregas-sftp --no-pager | grep -Ei 'accepted|failed|invalid' | tail -10"

sec "AUDITORIA"
run "command -v auditd auditctl || echo 'auditd no instalado'"

sec "COMPONENTES EXPUESTOS"
run "ssh -V"
run "openssl version"
run "Xorg -version 2>&1 | head -3"
run "ls -l /usr/bin/Xorg"
run "command -v gcc make && echo 'compilador presente'"
} > "$OUT" 2>&1
chmod 600 "$OUT"
echo "Relevamiento guardado en $OUT ($(wc -l < "$OUT") lineas)"
