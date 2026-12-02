#!/bin/bash
# xterm y Fluxbox
source "$(dirname "$0")/comun.sh"
p_xterm() { abrir xterm-411.tgz
            sed -i '/v0/{n;s/new:/new:kb=^?:/}' termcap
            printf '\tkbs=\\177,\n' >> terminfo
            TERMINFO=/usr/share/terminfo ./configure $XORG_CONFIG --with-app-defaults=/etc/X11/app-defaults
            make; make install; mkdir -pv /usr/share/applications; cp -v *.desktop /usr/share/applications/
            cat >> /etc/X11/app-defaults/XTerm << "EOT"
*VT100*locale: true
*VT100*faceName: Monospace
*VT100*faceSize: 10
*backarrowKeyIsErase: true
*ptyInitialErase: true
EOT
            cerrar; }
p_flux()  { abrir fluxbox-1.3.7.tar.xz; sed -i '/text_prop.value > 0/s/>/!=/' util/fluxbox-remote.cc
            ./configure --prefix=/usr; make; make install
            mkdir -pv /usr/share/xsessions
            cat > /usr/share/xsessions/fluxbox.desktop << "EOT"
[Desktop Entry]
Encoding=UTF-8
Name=Fluxbox
Comment=This session logs you into Fluxbox
Exec=startfluxbox
Type=Application
EOT
            cerrar; }
p_user()  { for u in /home/joaquin; do
              mkdir -p $u/.fluxbox; cp -v /usr/share/fluxbox/{init,keys,menu} $u/.fluxbox/
              echo startfluxbox > $u/.xinitrc; chown -R joaquin:joaquin $u/.fluxbox $u/.xinitrc; done; }
paso 33-xterm   p_xterm
paso 34-fluxbox p_flux
paso 35-config-joaquin p_user
echo "ETAPA 6 TERMINADA"
