#!/system/bin/sh
# Read-only installer selection, never an authorization to restart a host.
MODPATH=${0%/*}
[ -f "$MODPATH/native-control/legacy-candidate.json" ] || exit 1
LSHAL=${LDSP_LSHAL_BIN:-/system/bin/lshal}
TIMEOUT=${LDSP_TIMEOUT_BIN:-/system/bin/timeout}
PROC=${LDSP_PROC_ROOT:-/proc}
OD=${LDSP_OD_BIN:-/system/bin/od}
GETPROP=${LDSP_GETPROP_BIN:-/system/bin/getprop}
# Resolve the registered HIDL factory conservatively. Some lshal versions omit
# the server PID; in that case corroborate the single registered factory with
# a unique live vendor audio service whose ELF ABI and libeffects mapping agree.
listing=$("$TIMEOUT" 5 "$LSHAL" 2>/dev/null) || exit 1
registration=$(printf '%s\n' "$listing" | awk '
    {
        if ($1 ~ /^D/ && $2 == "Y" &&
            $3 ~ /^android[.]hardware[.]audio[.]effect@[0-9]+[.][0-9]+::IEffectsFactory\/default$/) {
            count++
            if ($5 ~ /^[1-9][0-9]*$/) pid=$5
        }
    }
    END { if (count == 1) print (pid == "" ? "N/A" : pid) }
')
[ -n "$registration" ] || exit 1
set -- $registration
[ "$#" -eq 1 ] || exit 1

if [ "$1" != N/A ]; then
    p="$PROC/$1"
else
    # A missing D-row PID is not replaced with lshal's FC/client PID: AOSP
    # reports passthrough clients there, which are not authoritative owners.
    candidates=
    for exe in "$PROC"/[0-9]*/exe; do
        [ -L "$exe" ] || [ -e "$exe" ] || continue
        host=$(readlink "$exe" 2>/dev/null) || continue
        case "$host" in
            /vendor/bin/*audio*service*|/vendor/bin/*service*audio*|\
            /odm/bin/*audio*service*|/odm/bin/*service*audio*) ;;
            *) continue ;;
        esac
        procdir=${exe%/exe}
        grep -qE '/(vendor|odm)/lib/libeffects[.]so([[:space:]]|$)' "$procdir/maps" 2>/dev/null || continue
        header=$("$OD" -An -tx1 -N20 "$procdir/exe" 2>/dev/null | tr -d ' \n')
        case "$header" in 7f454c460101*002800) candidates="$candidates ${procdir##*/}" ;; esac
    done
    set -- $candidates
    [ "$#" -eq 1 ] || exit 1
    p="$PROC/$1"
fi
case "$(readlink "$p/exe")" in
    /vendor/bin/*audio*service*|/vendor/bin/*service*audio*|\
    /odm/bin/*audio*service*|/odm/bin/*service*audio*) ;;
    *) exit 1 ;;
esac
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
