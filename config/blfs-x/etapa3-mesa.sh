#!/bin/bash
# libdrm, Mako, PyYAML, Mesa (solo X11, sin LLVM ni Vulkan: drivers svga y softpipe)
source "$(dirname "$0")/comun.sh"
p_drm()  { abrir libdrm-2.4.134.tar.xz
           mkdir build; cd build; meson setup --prefix=$XORG_PREFIX --buildtype=release -D udev=true -D valgrind=disabled ..; ninja; ninja install; cd ..; cerrar; }
p_mako() { abrir mako-1.4.1.tar.gz; pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD; pip3 install --no-index --find-links dist --no-user Mako; cerrar; }
p_yaml() { abrir pyyaml-6.0.3.tar.gz; pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD; pip3 install --no-index --find-links dist --no-user PyYAML; cerrar; }
p_mesa() { abrir mesa-26.1.7.tar.xz; patch -Np1 -i ../mesa-add_xdemos-5.patch
           mkdir build; cd build
           meson setup .. --prefix=$XORG_PREFIX --buildtype=release \
             -D platforms=x11 -D gallium-drivers=svga,softpipe -D vulkan-drivers= \
             -D llvm=disabled -D valgrind=disabled -D video-codecs= -D libunwind=disabled
           ninja; ninja install; cp -r ../docs -T /usr/share/doc/mesa-26.1.7; cd ..; cerrar; }
paso 14-libdrm p_drm
paso 15-mako   p_mako
paso 16-pyyaml p_yaml
paso 17-mesa   p_mesa
echo "ETAPA 3 TERMINADA"
