#!/bin/bash
# Pixman, libepoxy, Xorg-Server, mtdev, libevdev, libinput, xf86-input-libinput, xinit
source "$(dirname "$0")/comun.sh"
p_pixman() { abrir pixman-0.46.4.tar.gz; mkdir build; cd build; meson setup --prefix=/usr --buildtype=release ..; ninja; ninja install; cd ..; cerrar; }
p_epoxy()  { abrir libepoxy-1.5.10.tar.xz; mkdir build; cd build; meson setup --prefix=/usr --buildtype=release ..; ninja; ninja install; cd ..; cerrar; }
p_xorg()   { abrir xorg-server-21.1.24.tar.xz; patch -Np1 -i ../xorg-server-21.1.24-tearfree_backport-1.patch
             mkdir build; cd build
             meson setup .. --prefix=$XORG_PREFIX --localstatedir=/var -D glamor=true -D secure-rpc=false -D xkb_output_dir=/var/lib/xkb
             ninja; ninja install; mkdir -pv /etc/X11/xorg.conf.d; cd ..; cerrar; }
p_mtdev()  { abrir mtdev-1.1.7.tar.bz2; ./configure --prefix=/usr --disable-static; make; make install; cerrar; }
p_evdev()  { abrir libevdev-1.13.6.tar.xz; mkdir build; cd build; meson setup .. --prefix=$XORG_PREFIX --buildtype=release -D documentation=disabled -D tests=disabled; ninja; ninja install; cd ..; cerrar; }
p_input()  { abrir libinput-1.31.3.tar.gz; mkdir build; cd build; meson setup .. --prefix=$XORG_PREFIX --buildtype=release -D debug-gui=false -D tests=false -D libwacom=false -D udev-dir=/usr/lib/udev; ninja; ninja install; cd ..; cerrar; }
p_drvin()  { abrir xf86-input-libinput-1.5.0.tar.xz; ./configure $XORG_CONFIG; make; make install; cerrar; }
p_xinit()  { abrir xinit-1.4.4.tar.xz; ./configure $XORG_CONFIG --with-xinitdir=/etc/X11/app-defaults; make; make install; ldconfig
             chmod u+s $XORG_PREFIX/bin/Xorg
             sed -i '/$serverargs $vtarg/ s/serverargs/: #&/' $XORG_PREFIX/bin/startx; cerrar; }
paso 25-pixman      p_pixman
paso 26-libepoxy    p_epoxy
paso 27-xorg-server p_xorg
paso 28-mtdev       p_mtdev
paso 29-libevdev    p_evdev
paso 30-libinput    p_input
paso 31-xf86-input-libinput p_drvin
paso 32-xinit       p_xinit
echo "ETAPA 5 TERMINADA"
