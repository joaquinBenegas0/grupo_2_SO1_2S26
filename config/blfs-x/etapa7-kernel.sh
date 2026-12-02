#!/bin/bash
# Recompila el kernel 7.1.8 con DRM (video de VirtualBox) y evdev (teclado/mouse para Xorg)
source "$(dirname "$0")/comun.sh"
p_kernel() {
  cd /sources/linux-7.1.8
  scripts/config -e DRM -e DRM_VMWGFX -e DRM_VBOXVIDEO -e DRM_VGEM -e DRM_SIMPLEDRM -e SYSFB_SIMPLEFB \
                 -e DRM_FBDEV_EMULATION -e FRAMEBUFFER_CONSOLE -e INPUT_EVDEV
  make olddefconfig
  grep -E "^CONFIG_(DRM|DRM_VMWGFX|DRM_VBOXVIDEO|DRM_SIMPLEDRM|INPUT_EVDEV)=" .config
  make
  make modules_install
  cp -v /boot/vmlinuz-7.1.8-lfs-13.1-systemd /boot/vmlinuz-7.1.8-lfs-13.1-systemd.sin-drm
  cp -v arch/x86/boot/bzImage /boot/vmlinuz-7.1.8-lfs-13.1-systemd
  cp -v System.map /boot/System.map-7.1.8
  cp -v .config /boot/config-7.1.8
}
paso 36-kernel-drm p_kernel
grep -E "^CONFIG_(DRM|DRM_VMWGFX|DRM_VBOXVIDEO|DRM_SIMPLEDRM|INPUT_EVDEV)=" /sources/linux-7.1.8/.config
echo "ETAPA 7 TERMINADA"
