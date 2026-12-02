#!/bin/bash
# EntregaLFS - junta configuraciones y logs para el repo (solo copia; no cambia nada)
# Uso (root): bash recolectar-repo.sh  ->  /home/joaquin/repo-lfs.tar.gz
PATH=/usr/sbin:/usr/bin:/sbin:/bin
D=/root/repo-lfs; rm -rf $D; mkdir -p $D/config/lfs $D/config/perfil $D/config/hardening $D/blfs-x-logs
cp /boot/config-7.1.8                      $D/config/lfs/kernel-7.1.8.config
sed -E 's/(password_pbkdf2 [^ ]+ ).*/\1<HASH OMITIDO>/' /boot/grub/grub.cfg > $D/config/lfs/grub.cfg
cp /etc/fstab /etc/hostname /etc/hosts /etc/vconsole.conf /etc/locale.conf /etc/inputrc /etc/shells $D/config/lfs/
cp /etc/systemd/network/10-eth-dhcp.network $D/config/lfs/
cp /etc/ssh/sshd_entregas_config /etc/systemd/system/entregas-sftp.service $D/config/perfil/
cp /etc/ssh/sshd_config.d/*.conf $D/config/hardening/ 2>/dev/null
cp /etc/entregalfs/suid-autorizados.txt $D/config/hardening/
cp /etc/systemd/journald.conf.d/*.conf $D/config/hardening/ 2>/dev/null
cp /sources/blfs/x/logs/*.log $D/blfs-x-logs/ 2>/dev/null
ls -l /etc/ssh/sshd_config.d/ /boot/grub/grub.cfg /srv/entregas/*/subidas -d > $D/config/hardening/permisos-finales.txt 2>&1
tar -czf /home/joaquin/repo-lfs.tar.gz -C /root repo-lfs
chown joaquin /home/joaquin/repo-lfs.tar.gz
echo "Listo: /home/joaquin/repo-lfs.tar.gz"; tar -tzf /home/joaquin/repo-lfs.tar.gz | grep -v '\.log$'
echo "logs de BLFS: $(ls $D/blfs-x-logs | wc -l)"
grep -c 'HASH OMITIDO' $D/config/lfs/grub.cfg | sed 's/^/hash de GRUB oculto: /'
