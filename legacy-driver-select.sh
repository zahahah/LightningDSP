#!/system/bin/sh
# Read-only installer selection, never an authorization to restart a host.
MODPATH=${0%/*}
[ -f "$MODPATH/native-control/legacy-candidate.json" ] || exit 1
LSHAL=${LDSP_LSHAL_BIN:-/system/bin/lshal}
TIMEOUT=${LDSP_TIMEOUT_BIN:-/system/bin/timeout}
PROC=${LDSP_PROC_ROOT:-/proc}
OD=${LDSP_OD_BIN:-/system/bin/od}
GETPROP=${LDSP_GETPROP_BIN:-/system/bin/getprop}
# Match the registered server, never client PIDs or passthrough search paths.
pids=$("$TIMEOUT" 5 "$LSHAL" 2>/dev/null | awk '
    $1 ~ /^D/ && $2 == "Y" &&
    $3 ~ /^android[.]hardware[.]audio[.]effect@[0-9]+[.][0-9]+::IEffectsFactory\/default$/ &&
    $5 ~ /^[0-9]+$/ {print $5}' | sort -u)
set -- $pids
[ "$#" -eq 1 ] || exit 1
p="$PROC/$1"
case "$(readlink "$p/exe")" in /vendor/bin/*audio*|/odm/bin/*audio*) ;; *) exit 1 ;; esac
header=$("$OD" -An -tx1 -N20 "$p/exe" 2>/dev/null | tr -d ' \n')
case "$header" in
    7f454c460101*0[23]002800)
        grep -qE '/(vendor|odm)/lib/libeffects[.]so$' "$p/maps" || exit 1
        echo legacy-armv7 ;;
    7f454c460201*0[23]00b700)
        # Explicit diagnostic opt-in; never replace working ARM64 HIDL hosts broadly.
        [ -f "$MODPATH/native-control/legacy-arm64-opt-in" ] || exit 1
        [ "$("$GETPROP" ro.build.version.sdk)" = 34 ] || exit 1
        grep -qE '/(vendor|odm)/lib64/libeffects[.]so$' "$p/maps" || exit 1
        echo legacy-arm64 ;;
    *) exit 1 ;;
esac
