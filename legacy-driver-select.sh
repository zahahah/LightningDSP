#!/system/bin/sh
# Read-only installer selection, never an authorization to restart a host.
MODPATH=${0%/*}
[ -f "$MODPATH/native-control/legacy-candidate.json" ] || exit 1
LSHAL=${LDSP_LSHAL_BIN:-/system/bin/lshal}
TIMEOUT=${LDSP_TIMEOUT_BIN:-/system/bin/timeout}
PROC=${LDSP_PROC_ROOT:-/proc}
OD=${LDSP_OD_BIN:-/system/bin/od}
GETPROP=${LDSP_GETPROP_BIN:-/system/bin/getprop}
# Prefer the PID on the registered server row.
listing=$("$TIMEOUT" 5 "$LSHAL" 2>/dev/null) || exit 1
pids=$(printf '%s\n' "$listing" | awk '
    $1 ~ /^D/ && $2 == "Y" &&
    $3 ~ /^android[.]hardware[.]audio[.]effect@[0-9]+[.][0-9]+::IEffectsFactory\/default$/ &&
    $5 ~ /^[0-9]+$/ {print $5}' | sort -u)
set -- $pids
fallback=false
if [ "$#" -eq 0 ]; then
    # This firmware omits the server PID in the registration row. A passthrough
    # row is only corroborating evidence, never enough to identify the host.
    firmware=$("$GETPROP" ro.product.model):$("$GETPROP" ro.build.version.sdk):$("$GETPROP" ro.build.version.incremental)
    [ "$firmware" = 'SM-G996B:35:G996BXXSJHZC2' ] || exit 1
    set -- $(printf '%s\n' "$listing" | awk '
        $3 ~ /^android[.]hardware[.]audio[.]effect@[0-9]+[.][0-9]+::IEffectsFactory\/default$/ {
            if ($1 ~ /^D/ && $2 == "Y") {
                registered++
                if ($3 == target && $5 == "N/A") matched++
            }
            if ($1 == "FC" && $2 == "?" && $3 == target &&
                $4 == "N/A" && $5 == "N/A" && $6 ~ /^[1-9][0-9]*$/) {
                clients++; pid=$6
            }
        }
        END { if (registered == 1 && matched == 1 && clients == 1) print pid }
    ' target='android.hardware.audio.effect@6.0::IEffectsFactory/default')
    [ "$#" -eq 1 ] || exit 1
    host=/vendor/bin/hw/android.hardware.audio.service
    [ "$(readlink "$PROC/$1/exe")" = "$host" ] || exit 1
    for exe in "$PROC"/[0-9]*/exe; do
        [ "$exe" = "$PROC/$1/exe" ] && continue
        [ "$(readlink "$exe" 2>/dev/null)" != "$host" ] || exit 1
    done
    fallback=true
fi
[ "$#" -eq 1 ] || exit 1
p="$PROC/$1"
case "$(readlink "$p/exe")" in /vendor/bin/*audio*|/odm/bin/*audio*) ;; *) exit 1 ;; esac
header=$("$OD" -An -tx1 -N20 "$p/exe" 2>/dev/null | tr -d ' \n')
case "$header" in
    7f454c460101*0[23]002800)
        grep -qE '/(vendor|odm)/lib/libeffects[.]so$' "$p/maps" || exit 1
        echo legacy-armv7 ;;
    7f454c460201*0[23]00b700)
        [ "$fallback" = false ] || exit 1
        # Explicit diagnostic opt-in; never replace working ARM64 HIDL hosts broadly.
        [ -f "$MODPATH/native-control/legacy-arm64-opt-in" ] || exit 1
        [ "$("$GETPROP" ro.build.version.sdk)" = 34 ] || exit 1
        grep -qE '/(vendor|odm)/lib64/libeffects[.]so$' "$p/maps" || exit 1
        echo legacy-arm64 ;;
    *) exit 1 ;;
esac
