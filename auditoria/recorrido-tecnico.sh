#!/bin/bash
# EntregaLFS - recorrido tecnico (secciones 7, 8 y 10 de la consigna). Solo lectura.
# Uso (root): bash recorrido-tecnico.sh  ->  /root/recorrido-tecnico-AAAAMMDD-HHMM.txt
PATH=/usr/sbin:/usr/bin:/sbin:/bin
OUT=/root/recorrido-tecnico-$(date +%Y%m%d-%H%M).txt
sec(){ printf '\n\n########## %s ##########\n' "$1"; }
run(){ printf '\n$ %s\n' "$*"; eval "$@" 2>&1; }
{
echo "EntregaLFS - recorrido tecnico   $(date '+%F %T %z')   $(hostname)"

sec "1. ARRANQUE: GRUB, kernel y systemd como PID 1"
run "sed -E 's/(password_pbkdf2 [^ ]+ ).*/\1<hash oculto>/' /boot/grub/grub.cfg"
run cat /proc/cmdline
run "dmesg | head -5"
run "dmesg | grep -iE 'Kernel command line|EXT4-fs.*mounted|Run /sbin/init|systemd\[1\]: systemd' | head -8"
run systemd-analyze
run "systemd-analyze critical-chain --no-pager | head -15"
run ps -p 1 -o pid,ppid,user,comm,args
run "pstree -p | head -40"
run readlink /sbin/init

sec "2. ARCHIVOS Y MONTAJES"
run cat /etc/fstab
run findmnt --real
run "findmnt -t proc,sysfs,devtmpfs,tmpfs,devpts,cgroup2"
run df -h
run "ls -ld / /etc /usr /var /home /tmp /boot /srv"
run "ls /"

sec "3. PROCESOS, USUARIOS Y PERMISOS"
run id
run id joaquin
run id alumno01
run "getent group admins estudiantes docentes"
run "ls -l /etc/passwd /etc/shadow /usr/bin/su /usr/bin/passwd"
run "ls -ld /srv/entregas /srv/entregas/alumno01 /srv/entregas/alumno01/subidas"
run "ps aux --sort=-rss | head -15"
run "ps -eo pid,user,unit,comm | grep -E 'sshd|systemd-journald|networkd|resolved' | head"

sec "4. DISPOSITIVOS E INTERFACES: /dev, /proc, /sys"
run "ls /dev | head -40"
run "ls -l /dev/sda* /dev/sdb* /dev/null /dev/tty1 2>/dev/null"
run "grep -m1 'model name' /proc/cpuinfo; grep -c ^processor /proc/cpuinfo"
run "head -3 /proc/meminfo"
run cat /proc/version
run "ls /sys/class/net /sys/block"
run cat /sys/class/net/enp0s8/address
run ip addr
run ip route
run cat /etc/systemd/network/10-eth-dhcp.network
run networkctl --no-pager

sec "5. SERVICIOS, PUERTOS Y REGISTROS"
run "systemctl list-units --type=service --state=running --no-pager"
run ss -tlnp
echo
echo "--- puerto -> proceso -> unidad ---"
ss -tlnpH | grep -oE ':[0-9]+ .*pid=[0-9]+' | sed -E 's/^:([0-9]+).*"([^"]+)",pid=([0-9]+).*/\1 \2 \3/' | sort -u -k1,1n |
while read -r puerto proc pid; do printf 'puerto %-5s proceso %-16s pid %-6s unidad %s\n' "$puerto" "$proc" "$pid" "$(ps -o unit= -p "$pid")"; done
run "systemctl status sshd --no-pager | head -12"
run "systemctl status entregas-sftp --no-pager | head -12"
run "systemctl cat entregas-sftp"
run "systemctl show entregas-sftp -p Requires,Wants,After,WantedBy,Restart,MainPID,ActiveState,UnitFileState"
run "systemctl list-dependencies multi-user.target --no-pager | head -25"
run "journalctl -b -u entregas-sftp --no-pager | tail -10"
run "journalctl -b -p warning --no-pager | tail -10"
run "journalctl --list-boots --no-pager | tail -4"

sec "6. SESION GRAFICA (componentes instalados)"
run "Xorg -version 2>&1 | head -3"
run "fluxbox -version 2>&1 | head -1"
run "xterm -version 2>&1 | head -1"
run "ls -l /usr/bin/Xorg /usr/bin/startx /home/joaquin/.xinitrc"
} > "$OUT" 2>&1
chmod 600 "$OUT"
echo "Recorrido guardado en $OUT ($(wc -l < "$OUT") lineas)"
