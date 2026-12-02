#!/bin/bash
# util-macros, xorgproto, libXau, libXdmcp, xcb-proto, libxcb, libpng, FreeType, Fontconfig
source "$(dirname "$0")/comun.sh"
p_macros()  { abrir util-macros-1.20.2.tar.xz; ./configure $XORG_CONFIG; make install; cerrar; }
p_proto()   { abrir xorgproto-2025.1.tar.xz; mkdir build; cd build; meson setup --prefix=$XORG_PREFIX ..; ninja; ninja install; mv -v $XORG_PREFIX/share/doc/xorgproto{,-2025.1}; cd ..; cerrar; }
p_xau()     { abrir libXau-1.0.12.tar.xz; ./configure $XORG_CONFIG; make; make check; make install; cerrar; }
p_xdmcp()   { abrir libXdmcp-1.1.5.tar.xz; ./configure $XORG_CONFIG --docdir='${datadir}'/doc/libXdmcp-1.1.5; make; make install; cerrar; }
p_xcbproto(){ abrir xcb-proto-1.17.0.tar.xz; PYTHON=python3 ./configure $XORG_CONFIG; make install; rm -f $XORG_PREFIX/lib/pkgconfig/xcb-proto.pc; cerrar; }
p_xcb()     { abrir libxcb-1.17.0.tar.xz; ./configure $XORG_CONFIG --without-doxygen --docdir='${datadir}'/doc/libxcb-1.17.0; LC_ALL=en_US.UTF-8 make; make install; chown -R root:root $XORG_PREFIX/share/doc/libxcb-1.17.0; cerrar; }
p_png()     { abrir libpng-1.6.58.tar.xz; ./configure --prefix=/usr --disable-static; make; make check; make install; install -vDm644 README libpng-manual.txt -t /usr/share/doc/libpng-1.6.58; cerrar; }
p_ft()      { abrir freetype-2.14.3.tar.xz; tar -xf ../freetype-doc-2.14.3.tar.xz --strip-components=2 -C docs
              sed -ri "s:.*(AUX_MODULES.*valid):\1:" modules.cfg
              sed -r "s:.*(#.*SUBPIXEL_RENDERING) .*:\1:" -i include/freetype/config/ftoption.h
              ./configure --prefix=/usr --disable-static --enable-freetype-config --with-harfbuzz=dynamic
              make; make install; cp -R docs -T /usr/share/doc/freetype-2.14.3; rm -f /usr/share/doc/freetype-2.14.3/freetype-config.1; cerrar; }
p_fc()      { abrir fontconfig-2.18.3.tar.xz
              ./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-docs --docdir=/usr/share/doc/fontconfig-2.18.3
              make; make install; cerrar; }
paso 01-util-macros p_macros
paso 02-xorgproto   p_proto
paso 03-libXau      p_xau
paso 04-libXdmcp    p_xdmcp
paso 05-xcb-proto   p_xcbproto
paso 06-libxcb      p_xcb
paso 07-libpng      p_png
paso 08-freetype    p_ft
paso 09-fontconfig  p_fc
echo "ETAPA 1 TERMINADA"
