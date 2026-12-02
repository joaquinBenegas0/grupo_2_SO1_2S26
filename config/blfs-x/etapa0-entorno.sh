#!/bin/bash
# Entorno de compilacion de Xorg (BLFS 13.1, "Introduction to Xorg-7")
source "$(dirname "$0")/comun.sh"
cat > /etc/profile.d/xorg.sh << "EOT"
XORG_PREFIX="/usr"
XORG_CONFIG="--prefix=$XORG_PREFIX --sysconfdir=/etc --localstatedir=/var --disable-static"
export XORG_PREFIX XORG_CONFIG
EOT
chmod 644 /etc/profile.d/xorg.sh
echo "Entorno listo:"; cat /etc/profile.d/xorg.sh
