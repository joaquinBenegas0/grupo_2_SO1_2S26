#!/bin/bash
# Xorg Libraries (32), libxcvt, xcb-util, XCB Utilities
source "$(dirname "$0")/comun.sh"
p_libs() {
  cd lib
  for package in $(grep -v '^#' ../lib-7.md5 | awk '{print $2}'); do
    packagedir=${package%.tar.?z*}
    echo "######## $packagedir"
    tar -xf $package; pushd $packagedir
    docdir="--docdir=$XORG_PREFIX/share/doc/$packagedir"
    case $packagedir in
      libXfont2-[0-9]* ) ./configure $XORG_CONFIG $docdir --disable-devel-docs; make; make install ;;
      libXt-[0-9]* )     ./configure $XORG_CONFIG $docdir --with-appdefaultdir=/etc/X11/app-defaults; make; make install ;;
      libXpm-[0-9]* )    ./configure $XORG_CONFIG $docdir --disable-open-zfile; make; make install ;;
      libpciaccess* | libxkbfile* ) meson setup --prefix=$XORG_PREFIX --buildtype=release build; ninja -C build; ninja -C build install ;;
      * ) ./configure $XORG_CONFIG $docdir; make; make install ;;
    esac
    popd; rm -rf $packagedir; /sbin/ldconfig
  done
  ln -svf $XORG_PREFIX/lib/X11 /usr/lib/X11 || true
  ln -svf $XORG_PREFIX/include/X11 /usr/include/X11 || true
}
p_xcvt()  { abrir libxcvt-0.1.3.tar.xz; mkdir build; cd build; meson setup --prefix=$XORG_PREFIX --buildtype=release ..; ninja; ninja install; cd ..; cerrar; }
p_xcbu()  { abrir xcb-util-0.4.1.tar.xz; ./configure $XORG_CONFIG; make; make install; cerrar; }
p_xcbus() {
  cd xcb-utils
  for package in $(grep -v '^#' ../xcb-utils.md5 | awk '{print $2}'); do
    packagedir=${package%.tar.?z*}; echo "######## $packagedir"
    tar -xf $package; pushd $packagedir; ./configure $XORG_CONFIG; make; make install; popd; rm -rf $packagedir
  done
}
paso 10-xorg-libs     p_libs
paso 11-libxcvt       p_xcvt
paso 12-xcb-util      p_xcbu
paso 13-xcb-utilities p_xcbus
echo "ETAPA 2 TERMINADA"
