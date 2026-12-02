#!/bin/bash
# =============================================================================
# auditar-entregalfs.sh - Herramienta de auditoria de EntregaLFS (grupo 2, SO1 2026)
# Alcance: solo el LFS 13.1-systemd del grupo. NO modifica la configuracion.
# Uso:  auditar-entregalfs.sh [-o DIRECTORIO] [-e ETIQUETA]
#       -o  donde guardar los informes (por defecto /var/log/entregalfs-auditoria)
#       -e  etiqueta de la ejecucion, p. ej. "inicial" o "final"
# Estados: PASS = la evidencia confirma el cumplimiento
#          FAIL = la evidencia confirma un incumplimiento
#          WARN = no se pudo concluir (falta privilegio, archivo o dependencia)
# =============================================================================
VERSION="1.0.0"
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export LC_ALL=C
DIR=/var/log/entregalfs-auditoria
ETIQUETA=ejecucion
while getopts "o:e:h" opt; do
  case $opt in
    o) DIR=$OPTARG ;;
    e) ETIQUETA=$OPTARG ;;
    *) sed -n '3,11p' "$0"; exit 0 ;;
  esac
done

SSHD_ADMIN=/etc/ssh/sshd_config
SSHD_ENT=/etc/ssh/sshd_entregas_config
GRUB_CFG=/boot/grub/grub.cfg
AREA=/srv/entregas
LISTA_SUID=/etc/entregalfs/suid-autorizados.txt
SHELLS_NO_LOGIN="/usr/sbin/nologin /sbin/nologin /usr/bin/false /bin/false"

IDS=(); NOMBRES=(); ESTADOS=(); EVIDENCIAS=(); EXPLICACIONES=()
registrar() {   # id nombre estado evidencia explicacion
  IDS+=("$1"); NOMBRES+=("$2"); ESTADOS+=("$3"); EVIDENCIAS+=("$4"); EXPLICACIONES+=("$5")
}
es_root() { [ "$(id -u)" -eq 0 ]; }
es_shell_no_login() { local s; for s in $SHELLS_NO_LOGIN; do [ "$1" = "$s" ] && return 0; done; return 1; }
sshd_valor() {  # archivo clave [contexto -C]  -> valor efectivo (minusculas)
  local f=$1 k=$2 c=${3:-}
  if [ -n "$c" ]; then sshd -T -f "$f" -C "$c" 2>/dev/null; else sshd -T -f "$f" 2>/dev/null; fi \
    | awk -v k="$k" 'tolower($1)==k { $1=""; sub(/^ /,""); v = v (v?",":"") $0 } END { print v }'
}
miembros_grupo() {  # usuarios cuyo grupo primario o secundario es $1
  local gid
  gid=$(getent group "$1" | cut -d: -f3) || return
  { awk -F: -v g="$gid" '$4==g{print $1}' /etc/passwd
    getent group "$1" | cut -d: -f4 | tr ',' '\n'; } | grep -v '^$' | sort -u
}

# --- CAT-SSH-01 Root sin acceso remoto directo ---------------------------------
c_ssh01() {
  local id=CAT-SSH-01 n="Root sin acceso remoto directo"
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "sshd -T requiere root para leer las claves y la configuracion efectiva."; return; fi
  command -v sshd >/dev/null || { registrar $id "$n" WARN "sshd no encontrado" "No se puede obtener la configuracion efectiva."; return; }
  local a e ev
  a=$(sshd_valor $SSHD_ADMIN permitrootlogin)
  e=$( [ -f $SSHD_ENT ] && sshd_valor $SSHD_ENT permitrootlogin "user=root,host=x,addr=127.0.0.1" || echo "no-instalado")
  ev="puerto 22: PermitRootLogin=$a; puerto 2222: PermitRootLogin=$e"
  if [ -z "$a" ]; then registrar $id "$n" WARN "$ev" "sshd -T no devolvio PermitRootLogin (configuracion invalida?)."
  elif [ "$a" = "no" ] && { [ "$e" = "no" ] || [ "$e" = "no-instalado" ]; }; then
    registrar $id "$n" PASS "$ev" "Ninguna instancia de sshd acepta login directo de root."
  else
    registrar $id "$n" FAIL "$ev" "Se espera PermitRootLogin=no en todas las instancias; prohibit-password todavia permite root con clave publica."
  fi
}

# --- CAT-SSH-03 Acceso remoto limitado -----------------------------------------
c_ssh03() {
  local id=CAT-SSH-03 n="Acceso remoto limitado (SSH de administracion)"
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "sshd -T requiere root."; return; fi
  command -v sshd >/dev/null || { registrar $id "$n" WARN "sshd no encontrado" "No se puede obtener la configuracion efectiva."; return; }
  local au ag mat lgt cai cac fw fallas=()
  au=$(sshd_valor $SSHD_ADMIN allowusers); ag=$(sshd_valor $SSHD_ADMIN allowgroups)
  mat=$(sshd_valor $SSHD_ADMIN maxauthtries); lgt=$(sshd_valor $SSHD_ADMIN logingracetime)
  cai=$(sshd_valor $SSHD_ADMIN clientaliveinterval); cac=$(sshd_valor $SSHD_ADMIN clientalivecountmax)
  fw=$(sshd_valor $SSHD_ADMIN allowtcpforwarding)
  [ -z "$mat" ] && { registrar $id "$n" WARN "sshd -T sin salida" "La configuracion de $SSHD_ADMIN no se pudo evaluar (invalida?)."; return; }
  [ -z "$au$ag" ]                         && fallas+=("sin AllowUsers/AllowGroups")
  [ "${mat:-99}" -gt 4 ]                  && fallas+=("MaxAuthTries=$mat (>4)")
  [ "${lgt:-999}" -gt 60 ]                && fallas+=("LoginGraceTime=$lgt (>60)")
  { [ "${cai:-0}" -eq 0 ] || [ "${cai:-0}" -gt 900 ]; } && fallas+=("ClientAliveInterval=$cai (debe ser 1-900)")
  [ "${cac:-99}" -gt 3 ]                  && fallas+=("ClientAliveCountMax=$cac (>3)")
  [ "$fw" != "no" ]                       && fallas+=("AllowTcpForwarding=$fw")
  local ev="AllowUsers=[$au] AllowGroups=[$ag] MaxAuthTries=$mat LoginGraceTime=$lgt ClientAliveInterval=$cai ClientAliveCountMax=$cac AllowTcpForwarding=$fw"
  if [ ${#fallas[@]} -eq 0 ]; then registrar $id "$n" PASS "$ev" "El puerto 22 solo admite usuarios/grupos autorizados y aplica limites de autenticacion y sesion."
  else registrar $id "$n" FAIL "$ev" "Incumple: $(IFS=';'; echo "${fallas[*]}")."; fi
}

# --- CAT-IDN-03 Cuentas de servicio no interactivas ----------------------------
c_idn03() {
  local id=CAT-IDN-03 n="Cuentas de servicio no interactivas"
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "Leer /etc/shadow requiere root."; return; fi
  [ -r /etc/shadow ] || { registrar $id "$n" WARN "/etc/shadow ilegible" "No se puede verificar las contrasenas."; return; }
  local malas=() total=0 u uid sh pw
  while IFS=: read -r u _ uid _ _ _ sh; do
    [ "$uid" -ge 1000 ] 2>/dev/null && [ "$uid" -ne 65534 ] && continue
    [ "$u" = root ] && continue
    total=$((total+1))
    pw=$(awk -F: -v u="$u" '$1==u{print $2}' /etc/shadow)
    es_shell_no_login "$sh" || malas+=("$u:shell=$sh")
    case "$pw" in
      '!'*|'*'*|x) ;;                       # bloqueada o sin hash valido
      '') malas+=("$u:contrasena-vacia") ;;
      *)  malas+=("$u:contrasena-utilizable") ;;
    esac
  done < /etc/passwd
  if [ ${#malas[@]} -eq 0 ]; then
    registrar $id "$n" PASS "$total cuentas de sistema (UID<1000 y nobody, sin root) revisadas" "Ninguna tiene shell de login ni contrasena utilizable."
  else
    registrar $id "$n" FAIL "${malas[*]}" "Cuentas de sistema con shell de login o contrasena utilizable."
  fi
}

# --- CAT-PER-03 Inventario SUID/SGID -------------------------------------------
c_per03() {
  local id=CAT-PER-03 n="Inventario SUID/SGID"
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "Recorrer todo el sistema de archivos requiere root."; return; fi
  if [ ! -r $LISTA_SUID ]; then
    local cnt; cnt=$(find / -xdev -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | wc -l)
    registrar $id "$n" FAIL "$cnt binarios SUID/SGID; no existe la lista justificada $LISTA_SUID" "Sin lista autorizada no hay justificacion para ningun binario SUID/SGID."; return
  fi
  local extra=() modo=() f m esperado
  while read -r f; do
    esperado=$(awk -v f="$f" '$1==f{print $2}' $LISTA_SUID)
    m=$(stat -c '%a' "$f")
    if ! grep -q "^$f\b" $LISTA_SUID; then extra+=("$f($m)")
    elif [ -n "$esperado" ] && [ "$m" != "$esperado" ]; then modo+=("$f($m!=$esperado)"); fi
  done < <(find / -xdev -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | sort)
  local ev="no autorizados: ${extra[*]:-ninguno}; modo distinto: ${modo[*]:-ninguno}"
  if [ ${#extra[@]} -eq 0 ] && [ ${#modo[@]} -eq 0 ]; then registrar $id "$n" PASS "$ev" "Todos los SUID/SGID coinciden con $LISTA_SUID."
  else registrar $id "$n" FAIL "$ev" "Hay binarios SUID/SGID fuera de la lista justificada o con permisos distintos."; fi
}

# --- CAT-ARR-01 Gestor de arranque protegido -----------------------------------
c_arr01() {
  local id=CAT-ARR-01 n="Gestor de arranque protegido"
  [ -e $GRUB_CFG ] || { registrar $id "$n" WARN "$GRUB_CFG no existe" "No se encontro la configuracion de GRUB."; return; }
  local perm dueno; perm=$(stat -c '%a' $GRUB_CFG); dueno=$(stat -c '%U:%G' $GRUB_CFG)
  if [ ! -r $GRUB_CFG ]; then registrar $id "$n" WARN "grub.cfg $perm $dueno, ilegible" "Leer grub.cfg requiere root (eso ya indica que esta protegido)."; return; fi
  local su pw fallas=()
  su=$(grep -cE '^\s*set\s+superusers=' $GRUB_CFG); pw=$(grep -cE '^\s*password_pbkdf2\s' $GRUB_CFG)
  [ "$su" -eq 0 ] && fallas+=("sin superusers")
  [ "$pw" -eq 0 ] && fallas+=("sin password_pbkdf2")
  [ "$dueno" != "root:root" ] && fallas+=("propietario $dueno")
  [ $(( 0$perm & 077 )) -ne 0 ] && fallas+=("permisos $perm (se espera 600)")
  local ev="grub.cfg $perm $dueno; superusers=$su; password_pbkdf2=$pw"
  if [ ${#fallas[@]} -eq 0 ]; then registrar $id "$n" PASS "$ev" "Editar entradas o usar la consola de GRUB exige la contrasena del superusuario."
  else registrar $id "$n" FAIL "$ev" "Incumple: $(IFS=';'; echo "${fallas[*]}")."; fi
}

# --- CAT-LOG-01 Registro persistente -------------------------------------------
c_log01() {
  local id=CAT-LOG-01 n="Registro persistente"
  command -v journalctl >/dev/null || { registrar $id "$n" WARN "journalctl no encontrado" "No se puede consultar journald."; return; }
  local st boots
  st=$(systemd-analyze cat-config systemd/journald.conf 2>/dev/null | awk -F= '/^[[:space:]]*Storage=/{v=$2} END{print v}')
  st=${st:-auto}
  if ! es_root && ! id -nG | grep -qw systemd-journal; then registrar $id "$n" WARN "Storage=$st; sin acceso a los arranques" "Listar arranques requiere root o el grupo systemd-journal."; return; fi
  boots=$(journalctl --list-boots --no-pager -q 2>/dev/null | grep -c '^ *-\?[0-9]')
  local ev="Storage=$st; /var/log/journal $( [ -d /var/log/journal ] && echo existe || echo NO-existe ); arranques registrados=$boots"
  if [ "$st" = volatile ] || [ "$st" = none ] || { [ "$st" = auto ] && [ ! -d /var/log/journal ]; }; then
    registrar $id "$n" FAIL "$ev" "journald no guarda los eventos en disco: se pierden al reiniciar."
  elif [ "$boots" -lt 2 ]; then
    registrar $id "$n" WARN "$ev" "La configuracion es persistente pero solo hay un arranque: no se puede consultar uno anterior."
  elif [ "$st" = persistent ]; then
    registrar $id "$n" PASS "$ev" "Storage=persistent explicito y hay arranques anteriores consultables."
  else
    registrar $id "$n" PASS "$ev" "Persistente de hecho (Storage=auto con /var/log/journal) y hay arranques anteriores consultables."
  fi
}

# --- PROP-ENT-01 Aislamiento de estudiantes ------------------------------------
c_ent01() {
  local id=PROP-ENT-01 n="Aislamiento de estudiantes en el servicio de entregas"
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "sshd -T requiere root."; return; fi
  command -v sshd >/dev/null || { registrar $id "$n" WARN "sshd no encontrado" "No se puede obtener la configuracion efectiva."; return; }
  [ -f $SSHD_ENT ] || { registrar $id "$n" FAIL "$SSHD_ENT no existe" "El servicio de entregas no esta configurado."; return; }
  local us fallas=() u sh fc ch tty
  us=$(miembros_grupo estudiantes)
  [ -z "$us" ] && { registrar $id "$n" WARN "grupo estudiantes sin miembros" "No hay cuentas que verificar."; return; }
  for u in $us; do
    sh=$(getent passwd "$u" | cut -d: -f7)
    es_shell_no_login "$sh" || fallas+=("$u:shell=$sh")
    fc=$(sshd_valor $SSHD_ENT forcecommand "user=$u,host=x,addr=192.168.56.1")
    ch=$(sshd_valor $SSHD_ENT chrootdirectory "user=$u,host=x,addr=192.168.56.1")
    tty=$(sshd_valor $SSHD_ENT permittty "user=$u,host=x,addr=192.168.56.1")
    [[ "$fc" == internal-sftp* ]] || fallas+=("$u:ForceCommand=$fc")
    { [ -n "$ch" ] && [ "$ch" != none ]; } || fallas+=("$u:sin-chroot")
    [ "$tty" = no ] || fallas+=("$u:PermitTTY=$tty")
  done
  local ev="estudiantes: $(echo $us | tr ' ' ','); ForceCommand y ChrootDirectory verificados con sshd -T -C"
  if [ ${#fallas[@]} -eq 0 ]; then registrar $id "$n" PASS "$ev" "Cada estudiante tiene shell nologin y queda limitado a internal-sftp dentro de su chroot, sin TTY."
  else registrar $id "$n" FAIL "${fallas[*]}" "Algun estudiante podria obtener shell o salir de su area."; fi
}

# --- PROP-ENT-02 Permisos del area de entregas ---------------------------------
c_ent02() {
  local id=PROP-ENT-02 n="Permisos del area de entregas"
  [ -d $AREA ] || { registrar $id "$n" FAIL "$AREA no existe" "Falta el area de entregas."; return; }
  if ! es_root; then registrar $id "$n" WARN "sin privilegios" "Recorrer las carpetas de cada estudiante requiere root."; return; fi
  local fallas=() d u p o g f
  p=$(stat -c '%a %U:%G' $AREA)
  [ "$p" = "755 root:root" ] || fallas+=("$AREA=$p")
  for d in $AREA/*/; do
    d=${d%/}; u=$(basename "$d")
    p=$(stat -c '%a %U:%G' "$d")
    [ "$(stat -c %U "$d")" = root ] && [ $(( 0$(stat -c %a "$d") & 022 )) -eq 0 ] || fallas+=("$d=$p")
    if [ -d "$d/subidas" ]; then
      o=$(stat -c %U "$d/subidas"); g=$(stat -c %G "$d/subidas"); p=$(stat -c %a "$d/subidas")
      { [ "$o" = "$u" ] && [ "$g" = docentes ] && [ $(( 0$p & 007 )) -eq 0 ] && [ $(( 0$p & 020 )) -eq 0 ]; } \
        || fallas+=("$d/subidas=$p $o:$g")
      f=$(find "$d/subidas" -mindepth 1 -perm /007 2>/dev/null | head -3 | tr '\n' ' ')
      [ -n "$f" ] && fallas+=("accesibles-por-otros:$f")
    else
      fallas+=("$d sin subidas/")
    fi
  done
  local ev="$(ls -ld $AREA $AREA/*/subidas 2>/dev/null | awk '{print $1,$3":"$4,$NF}' | tr '\n' ';')"
  if [ ${#fallas[@]} -eq 0 ]; then registrar $id "$n" PASS "$ev" "Chroots de root sin escritura; cada subidas/ es del estudiante, lectura para docentes y nada para otros."
  else registrar $id "$n" FAIL "${fallas[*]}" "Un estudiante podria leer o modificar entregas ajenas, o sshd rechazaria el chroot."; fi
}

# --- Ejecucion -----------------------------------------------------------------
INICIO=$(date '+%Y-%m-%d %H:%M:%S %z')
c_ssh01; c_ssh03; c_idn03; c_per03; c_arr01; c_log01; c_ent01; c_ent02

NP=0; NF=0; NW=0
for e in "${ESTADOS[@]}"; do case $e in PASS) NP=$((NP+1));; FAIL) NF=$((NF+1));; WARN) NW=$((NW+1));; esac; done

# --- Salida en pantalla --------------------------------------------------------
printf '\nauditar-entregalfs v%s - %s - %s (%s)\n' "$VERSION" "$ETIQUETA" "$INICIO" "$(hostname)"
printf '%-12s %-5s %s\n' ID ESTADO CONTROL
for i in "${!IDS[@]}"; do
  printf '%-12s %-5s %s\n' "${IDS[$i]}" "${ESTADOS[$i]}" "${NOMBRES[$i]}"
  printf '             evidencia: %s\n             %s\n' "${EVIDENCIAS[$i]}" "${EXPLICACIONES[$i]}"
done
printf '\nTOTAL: PASS=%d FAIL=%d WARN=%d\n' $NP $NF $NW

# --- Informes ------------------------------------------------------------------
if mkdir -p "$DIR" 2>/dev/null && [ -w "$DIR" ]; then
  BASE="$DIR/auditoria-$ETIQUETA-$(date +%Y%m%d-%H%M%S)"
  {
    echo "# Auditoria EntregaLFS - $ETIQUETA"
    echo
    echo "- Herramienta: auditar-entregalfs v$VERSION"
    echo "- Fecha y hora: $INICIO"
    echo "- Host: $(hostname) - $(uname -r)"
    echo "- Ejecutada por: $(id -un)"
    echo
    echo "| PASS | FAIL | WARN |"; echo "| --- | --- | --- |"; echo "| $NP | $NF | $NW |"
    echo
    echo "| ID | Estado | Control | Evidencia | Explicacion |"
    echo "| --- | --- | --- | --- | --- |"
    for i in "${!IDS[@]}"; do
      echo "| ${IDS[$i]} | ${ESTADOS[$i]} | ${NOMBRES[$i]} | ${EVIDENCIAS[$i]//|/\\|} | ${EXPLICACIONES[$i]//|/\\|} |"
    done
  } > "$BASE.md"
  jesc() { local s=${1//\\/\\\\}; s=${s//\"/\\\"}; printf '%s' "$s"; }
  {
    printf '{"herramienta":"auditar-entregalfs","version":"%s","etiqueta":"%s","fecha":"%s","host":"%s",' "$VERSION" "$(jesc "$ETIQUETA")" "$INICIO" "$(hostname)"
    printf '"totales":{"PASS":%d,"FAIL":%d,"WARN":%d},"controles":[' $NP $NF $NW
    for i in "${!IDS[@]}"; do
      [ $i -gt 0 ] && printf ','
      printf '{"id":"%s","estado":"%s","nombre":"%s","evidencia":"%s","explicacion":"%s"}' \
        "${IDS[$i]}" "${ESTADOS[$i]}" "$(jesc "${NOMBRES[$i]}")" "$(jesc "${EVIDENCIAS[$i]}")" "$(jesc "${EXPLICACIONES[$i]}")"
    done
    printf ']}\n'
  } > "$BASE.json"
  echo "Informes: $BASE.md y $BASE.json"
else
  echo "WARN: no se pudo escribir en $DIR; informes no guardados (use -o)."
fi
exit 0
