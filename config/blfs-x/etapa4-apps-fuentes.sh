#!/bin/bash
# xbitmaps, Xorg Applications, xcursor-themes, Xorg Fonts, XKeyboardConfig, luit, DejaVu
source "$(dirname "$0")/comun.sh"
p_bitmaps() { abrir xbitmaps-1.1.4.tar.xz; ./configure $XORG_CONFIG; make install; cerrar; }
p_apps() {
  cd app
  for package in $(grep -v '^#' ../app-7.md5 | awk '{print $2}'); do
    packagedir=${package%.tar.?z*}; echo "######## $packagedir"
    tar -xf $package; pushd $packagedir; ./configure $XORG_CONFIG; make; make install; popd; rm -rf $packagedir
  done
  rm -f $XORG_PREFIX/bin/xkeystone
}
p_cursor() { abrir xcursor-themes-1.0.7.tar.xz; ./configure --prefix=/usr; make; make install; cerrar; }
p_fonts() {
  cd font
  for package in $(grep -v '^#' ../font-7.md5 | awk '{print $2}'); do
    packagedir=${package%.tar.?z*}; echo "######## $packagedir"
    tar -xf $package; pushd $packagedir; ./configure $XORG_CONFIG; make; make install; popd; rm -rf $packagedir
  done
  install -v -d -m755 /usr/share/fonts
  ln -svfn $XORG_PREFIX/share/fonts/X11/OTF /usr/share/fonts/X11-OTF
  ln -svfn $XORG_PREFIX/share/fonts/X11/TTF /usr/share/fonts/X11-TTF
}
p_xkb() { abrir xkeyboard-config-2.48.tar.xz; mkdir build; cd build; meson setup --prefix=$XORG_PREFIX --buildtype=release ..; ninja
          if [ -d $XORG_PREFIX/share/X11/xkb ]; then rm -rf $XORG_PREFIX/share/X11/xkb; rm -f $XORG_PREFIX/share/man/man7/xkeyboard-config.7 $XORG_PREFIX/share/pkgconfig/xkeyboard-config.pc; fi
          ninja install; cd ..; cerrar; }
p_luit()   { abrir luit-20250912.tgz; ./configure $XORG_CONFIG; make; make install; cerrar; }
p_dejavu() { abrir dejavu-fonts-ttf-2.37.tar.bz2; install -v -d -m755 /usr/share/fonts/dejavu; install -v -m644 ttf/*.ttf /usr/share/fonts/dejavu; fc-cache -v /usr/share/fonts/dejavu; cerrar; }
paso 18-xbitmaps       p_bitmaps
paso 19-xorg-apps      p_apps
paso 20-xcursor-themes p_cursor
paso 21-xorg-fonts     p_fonts
paso 22-xkeyboard      p_xkb
paso 23-luit           p_luit
paso 24-dejavu         p_dejavu
echo "ETAPA 4 TERMINADA"
