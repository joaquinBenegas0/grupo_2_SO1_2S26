#!/bin/bash
# Descarga las fuentes de X Window (BLFS 13.1) en $LFS/sources/blfs/x
# Se ejecuta en Rocky como root, con $LFS montado.
set -u
: "${LFS:?Falta export LFS=/mnt/lfs}"
AQUI=$(cd "$(dirname "$0")" && pwd)
D=$LFS/sources/blfs/x
mkdir -p $D/lib $D/app $D/font $D/xcb-utils
cd $D
falla=0
while read -r url md5 resto; do
  case "$url" in ''|\#*) continue;; esac
  if [ "$url" = PATCH ]; then
    f=$md5; md5=-
    [ -f "$f" ] || wget -nv -c "https://www.linuxfromscratch.org/patches/blfs/13.1/$f" \
                || wget -nv -c "https://www.linuxfromscratch.org/patches/blfs/svn/$f" \
                || { echo "FALTA: $f"; falla=1; }
    continue
  fi
  f=${url##*/}
  if [[ "$url" == *"|"* ]]; then
    # varias fuentes posibles: se prueba cada una hasta obtener un archivo sano
    [ -f "$f" ] && ! gzip -t "$f" 2>/dev/null && rm -f "$f"
    if [ ! -f "$f" ]; then
      IFS='|' read -ra urls <<< "$url"
      for u in "${urls[@]}"; do
        wget -nv -O "$f" "$u" && gzip -t "$f" 2>/dev/null && { echo "descargado de: $u"; break; }
        rm -f "$f"
      done
    fi
    [ -f "$f" ] || { echo "FALTA: $f"; falla=1; continue; }
  else
    [ -f "$f" ] || wget -nv -c "$url" || { echo "FALTA: $f"; falla=1; continue; }
  fi
  if [ "$md5" != - ]; then
    echo "$md5  $f" | md5sum -c --quiet || { echo "MD5 MAL: $f"; falla=1; }
  else
    case "$f" in
      *.tgz|*.tar.gz) gzip -t "$f" && echo "sin md5 en el libro, archivo sano: $f" || { echo "ARCHIVO DANADO: $f"; falla=1; } ;;
      *.tar.bz2)      bzip2 -t "$f" && echo "sin md5 en el libro, archivo sano: $f" || { echo "ARCHIVO DANADO: $f"; falla=1; } ;;
    esac
  fi
done < $AQUI/fuentes.txt
for g in lib app font xcb-utils; do
  case $g in
    lib)  base=https://www.x.org/pub/individual/lib/;  m=lib-7.md5;;
    app)  base=https://www.x.org/pub/individual/app/;  m=app-7.md5;;
    font) base=https://www.x.org/pub/individual/font/; m=font-7.md5;;
    xcb-utils) base=https://xorg.freedesktop.org/archive/individual/lib/; m=xcb-utils.md5;;
  esac
  cp $AQUI/$m $D/
  ( cd $D/$g && awk '{print $2}' ../$m | wget -nv -i- -c -B $base && md5sum -c --quiet ../$m ) \
    || { echo "PROBLEMA EN GRUPO $g"; falla=1; }
done
echo
if [ $falla = 0 ]; then echo "DESCARGA COMPLETA Y MD5 OK"; else echo "HUBO ERRORES: revisar las lineas FALTA / MD5 MAL"; fi
