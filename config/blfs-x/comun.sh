# Funciones comunes. Se usa con: source comun.sh (dentro del chroot, como root)
set -u
X=/sources/blfs/x
LOGS=$X/logs; HECHOS=$X/hechos
mkdir -p $LOGS $HECHOS
export XORG_PREFIX=/usr
export XORG_CONFIG="--prefix=$XORG_PREFIX --sysconfdir=/etc --localstatedir=/var --disable-static"
as_root() { "$@"; }
export -f as_root

# paso NOMBRE funcion : corre la funcion, guarda log, la marca como hecha
paso() {
  local n=$1 f=$2
  if [ -f $HECHOS/$n ]; then echo "  ya hecho: $n"; return 0; fi
  echo -n "==> $n ... "
  local t0=$SECONDS
  ( set -e; cd $X; $f ) > $LOGS/$n.log 2>&1
  local rc=$?
  if [ $rc -eq 0 ]; then
    touch $HECHOS/$n; echo "OK ($(( (SECONDS-t0)/60 )) min)"
  else
    echo "FALLO"; echo "---- ultimas lineas de $LOGS/$n.log ----"; tail -25 $LOGS/$n.log
    exit 1
  fi
}
# desempaqueta y entra; al terminar la funcion se borra el directorio
abrir() { tar -xf "$1"; cd "$(tar -tf "$1" | head -1 | cut -d/ -f1)"; }
cerrar() { local d=$PWD; cd $X; rm -rf "$d"; }
