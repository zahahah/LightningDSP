#!/system/bin/sh
# Mount first, then use only a validated firmware stop/start handler. Never kill
# guessed process names or broaden SELinux policy to manufacture readiness.
MODE=${1:-}
case "$MODE" in --auto-once|--retry|--check) ;; *) echo 'Usage: aidl-audio-recovery.sh --auto-once|--retry|--check' >&2; exit 2 ;; esac
MODPATH=${0%/*}

if [ -f "$MODPATH/diagnostic-mode.sh" ]; then
    . "$MODPATH/diagnostic-mode.sh"
else
    ldsp_diagnostics_enabled() { return 1; }
    ldsp_trace_to() { return 1; }
    ldsp_finish_trace() { return 0; }
fi
LOGDIR="$MODPATH/logs"
mkdir -p "$LOGDIR" || exit 1
PROC_ROOT=${LDSP_PROC_ROOT:-/proc}
INIT_ROOT=${LDSP_INIT_ROOT:-/proc/1/root}
BOOT_ID_FILE=${LDSP_BOOT_ID_FILE:-/proc/sys/kernel/random/boot_id}
ID_BIN=${LDSP_ID_BIN:-/system/bin/id}
FLOCK_BIN=${LDSP_FLOCK_BIN:-/system/bin/flock}
GETPROP_BIN=${LDSP_GETPROP_BIN:-/system/bin/getprop}
SETPROP_BIN=${LDSP_SETPROP_BIN:-/system/bin/setprop}
PIDOF_BIN=${LDSP_PIDOF_BIN:-/system/bin/pidof}
DUMPSYS_BIN=${LDSP_DUMPSYS_BIN:-/system/bin/dumpsys}
LINKER_BIN=${LDSP_LINKER_BIN:-/system/bin/linker64}
SLEEP_BIN=${LDSP_SLEEP_BIN:-/system/bin/sleep}
LOGCAT_BIN=${LDSP_LOGCAT_BIN:-/system/bin/logcat}
FACTORY=android.hardware.audio.effect.IFactory/default
UUID=f27317f4-c984-4de6-9a90-545759495bf2
GUARD="$LOGDIR/audio-hal-reload-aidl.boot-id"
LIFECYCLE_GUARD="$LOGDIR/audio-hal-reload-aidl.lifecycle"

finish() {
    printf '%s\n' "$1" | tee "$LOGDIR/aidl-audio-recovery.status" >"$LOGDIR/audio-hal-recovery.status"
    cat "$LOGDIR/aidl-audio-recovery.status"
    exit "${2:-1}"
}
aidl_factory_pid() {
    result=$("$DUMPSYS_BIN" -t 2 --pid "$FACTORY" 2>/dev/null)
    case "$result" in ''|*[!0-9]*) return 1 ;; esac
    [ "$result" -gt 1 ] && printf '%s\n' "$result"
}
factory_pid() {
    result=$(aidl_factory_pid)
    case "$result" in
        ''|*[!0-9]*)
            sh "$MODPATH/effect-host.sh" --hidl-pid 2>/dev/null ;;
        *) printf '%s\n' "$result" ;;
    esac
}
unique_pid() {
    ids=$("$PIDOF_BIN" "${1##*/}" 2>/dev/null) || return 1
    set -- $ids
    [ "$#" -eq 1 ] || return 1
    case "$1" in ''|*[!0-9]*) return 1 ;; esac
    printf '%s\n' "$1"
}
# PID alone can be reused. Read starttime (field 22) after the final comm
# delimiter, since /proc/stat names can contain spaces and parentheses.
process_identity() {
    line=$(cat "$PROC_ROOT/$1/stat" 2>/dev/null) || return 1
    case "$line" in "$1 ("*") "*) ;; *) return 1 ;; esac
    fields=${line##*) }
    printf '%s\n' "$fields" | awk '
        $2 ~ /^[0-9]+$/ && $20 ~ /^[0-9]+$/ && $20 > 0 { print $2, $20; ok=1 }
        END { if (!ok) exit 1 }
    '
}
framework_identity() {
    zpid=$(unique_pid /system/bin/zygote64) || return 1
    spid=$(unique_pid /system/bin/system_server) || return 1
    [ "$(readlink "$PROC_ROOT/$zpid/exe")" = /system/bin/app_process64 ] &&
        [ "$(readlink "$PROC_ROOT/$spid/exe")" = /system/bin/app_process64 ] || return 1
    zidentity=$(process_identity "$zpid") && sidentity=$(process_identity "$spid") || return 1
    set -- $zidentity $sidentity
    [ "$#" = 4 ] && [ "$3" = "$zpid" ] && [ "$4" -ge "$2" ] || return 1
    printf '%s %s %s %s\n' "$zpid" "$2" "$spid" "$4"
}
running() { [ "$("$GETPROP_BIN" "init.svc.$1" 2>/dev/null)" = running ]; }
exynos_apex=/apex/com.android.hardware.audio.exynos
apex_owner_executable() {
    case "$1" in
        "$exynos_apex"/bin/android.hardware.audio.effect.service-aidl.exynos|"$exynos_apex"/bin/hw/android.hardware.audio.effect.service-aidl.exynos) return 0 ;;
        *) return 1 ;;
    esac
}
overlay_ok() {
    if [ -n "$apex_config" ]; then
        cmp -s "$source_lib" "$1$exynos_apex/lib64/soundfx/lightningdsplib.so" &&
            grep -Fq "uuid=\"$UUID\"" "$1$apex_config" 2>/dev/null
        return
    fi
    cmp -s "$source_lib" "$1/vendor/lib64/soundfx/lightningdsplib.so" &&
        grep -qi "$UUID" "$1/vendor/etc/audio_effects_config.xml" 2>/dev/null
}
library_mapped() {
    overlay_ok "$PROC_ROOT/$1/root" || return 1
    paths=$(awk '$NF ~ /\/lightningdsplib[.]so$/ { print $NF }' "$PROC_ROOT/$1/maps" 2>/dev/null)
    for mapped in $paths; do
        if [ -n "$apex_config" ]; then
            case "$mapped" in
                "$exynos_apex"/lib64/soundfx/lightningdsplib.so) return 0 ;;
                "$MODPATH"/.aidl-mount/*/lightningdsplib.so)
                    [ "$PROC_ROOT/$1/root$mapped" -ef "$PROC_ROOT/$1/root$exynos_apex/lib64/soundfx/lightningdsplib.so" ] && return 0 ;;
            esac
            continue
        fi
        case "$mapped" in
            /vendor/lib64/soundfx/lightningdsplib.so|/system/vendor/lib64/soundfx/lightningdsplib.so|"$MODPATH"/system/vendor/lib64/soundfx/lightningdsplib.so|"$MODPATH"/.aidl-mount/*/lightningdsplib.so)
                cmp -s "$source_lib" "$PROC_ROOT/$1/root$mapped" && return 0 ;;
        esac
    done
    return 1
}
native_diagnostics() {
    # The probe receipt is consumed by the readiness guard, not optional debug data.
    diagnostic_probe="$LOGDIR/aidl-recovery-probe.txt"
    if command -v ldsp_private_log >/dev/null 2>&1; then
        ldsp_private_log "$diagnostic_probe" || :
    fi
    diagnostic_status=/dev/null
    if ldsp_diagnostics_enabled && ldsp_private_log "$LOGDIR/aidl-recovery-native-status.txt"; then
        diagnostic_status="$LOGDIR/aidl-recovery-native-status.txt"
    fi
    helper=${LDSP_CONTROL_HELPER:-/vendor/bin/ldspctl}
    if [ -x "$helper" ] && cmp -s "$helper" "$MODPATH/system/vendor/bin/ldspctl"; then
        "${LDSP_TIMEOUT_BIN:-/system/bin/timeout}" 3 "$helper" probe >"$diagnostic_probe" 2>&1
        "${LDSP_TIMEOUT_BIN:-/system/bin/timeout}" 3 "$helper" status >"$diagnostic_status" 2>&1
        return
    fi
    printf 'helper=unavailable_or_mismatched\n' >"$diagnostic_probe"
}
snapshot() {
    # Never gate observations used to detect lifecycle changes during preflight.
    diagnostic_snapshot=/dev/null
    if ldsp_diagnostics_enabled && ldsp_private_log "$LOGDIR/aidl-recovery-$1.txt"; then
        diagnostic_snapshot="$LOGDIR/aidl-recovery-$1.txt"
    fi
    {
        printf 'boot_id=%s factory_pid=%s property=%s\n' "$boot_id" "$(factory_pid)" "$("$GETPROP_BIN" sys.audio.restart.hal)"
        cat "$work/targets"
        while read -r service exe old_pid; do
            printf '%s=%s pid=%s\n' "$service" "$("$GETPROP_BIN" "init.svc.$service")" "$(unique_pid "$exe")"
        done <"$work/targets"
        current=$(factory_pid)
        [ -z "$current" ] || grep -F lightningdsplib.so "$PROC_ROOT/$current/maps" 2>/dev/null
    } >"$diagnostic_snapshot"
}
# Require every originally running handler target to come back with a new PID.
# audioserver is observed, not explicitly restarted or assumed to survive.
reloaded() {
    running audioserver && [ "$("$GETPROP_BIN" sys.audio.restart.hal)" = 0 ] || return 1
    while read -r service exe old_pid; do
        running "$service" || return 1
        new_pid=$(unique_pid "$exe") || return 1
        [ "$new_pid" != "$old_pid" ] && [ "$(readlink "$PROC_ROOT/$new_pid/exe")" = "$exe" ] || return 1
    done <"$work/targets"
    if [ -n "$apex_config" ]; then
        current=$(aidl_factory_pid) || return 1
    else
        current=$(factory_pid) || return 1
    fi
    [ "$current" = "$(unique_pid "$owner_exe")" ] && [ "$current" != "$before_pid" ]
}

[ "$("$ID_BIN" -u 2>/dev/null)" = 0 ] || finish 'BLOCKED reason=root_required'
[ -f "$MODPATH/.AIDL" ] && [ ! -f "$MODPATH/disable" ] && [ ! -f "$MODPATH/skip_mount" ] &&
    [ ! -f "$MODPATH/.aidl-recovery-disabled" ] && [ ! -f "$MODPATH/.samsung-firmware-recovery-disabled" ] ||
    finish 'BLOCKED reason=module_or_recovery_disabled'
boot_id=$(cat "$BOOT_ID_FILE" 2>/dev/null)
case "$boot_id" in ''|*[!a-zA-Z0-9-]*) finish 'BLOCKED reason=boot_id_unavailable' ;; esac
grep -q "^READY late_load=1 boot_id=$boot_id " "$LOGDIR/late-load.status" 2>/dev/null || finish 'BLOCKED reason=late_load_not_prepared_this_boot'
[ -x "$FLOCK_BIN" ] || finish 'BLOCKED reason=lock_unavailable'
exec 0>"$LOGDIR/manual-audio-reload.lock" || finish 'BLOCKED reason=lock_open_failed'
"$FLOCK_BIN" -n 0 || finish 'BLOCKED reason=recovery_in_progress'
[ "$("$GETPROP_BIN" ro.audio.ignore_effects 2>/dev/null)" != true ] || finish 'BLOCKED reason=effects_disabled_by_firmware restart=not_requested'
source_lib="$MODPATH/system/vendor/lib64/soundfx/lightningdsplib.so"
[ -s "$source_lib" ] || finish 'BLOCKED reason=source_library_missing'
before_pid=$(factory_pid) || finish 'BLOCKED reason=factory_owner_unavailable'
owner_exe=$(readlink "$PROC_ROOT/$before_pid/exe")
apex_config=
if apex_owner_executable "$owner_exe"; then
    # A reported model or an APEX on disk does not identify the live factory.
    [ "$(aidl_factory_pid)" = "$before_pid" ] &&
        [ "$PROC_ROOT/$before_pid/root$owner_exe" -ef "$INIT_ROOT$owner_exe" ] &&
        [ "$PROC_ROOT/$before_pid/root$exynos_apex/lib64/soundfx" -ef "$INIT_ROOT$exynos_apex/lib64/soundfx" ] ||
        finish 'BLOCKED reason=exynos_apex_namespace_not_verified'
    apex_config="$exynos_apex/etc/audio_effects_config.xml"
    if [ ! -e "$INIT_ROOT$apex_config" ]; then
        [ ! -e "$INIT_ROOT/odm/etc/audio_effects_config.xml" ] ||
            finish 'BLOCKED reason=exynos_apex_config_ambiguous'
        apex_config=/vendor/etc/audio_effects_config.xml
    fi
    [ "$PROC_ROOT/$before_pid/root$apex_config" -ef "$INIT_ROOT$apex_config" ] ||
        finish 'BLOCKED reason=exynos_apex_config_not_visible'
else
    case "$owner_exe" in /vendor/bin/*audio*|/odm/bin/*audio*|/system/bin/*audio*|/system_ext/bin/*audio*) ;; *) finish 'BLOCKED reason=factory_executable_not_verified' ;; esac
fi
[ "$(unique_pid "$owner_exe")" = "$before_pid" ] || finish 'BLOCKED reason=factory_process_not_unique'
running audioserver || finish 'BLOCKED reason=audioserver_not_running'

mount_effect() {
    if [ -n "$apex_config" ]; then
        set -- "$1" --exynos-apex "$apex_config" "$before_pid"
    fi
    sh "$MODPATH/aidl-effect-mount.sh" "$@" >"$LOGDIR/aidl-effect-mount.log" 2>&1 ||
        finish 'BLOCKED reason=effect_mount_failed restart=not_requested'
}
if [ -z "$apex_config" ]; then
    if [ "$MODE" = --check ]; then
        mount_effect --check
    else
        mount_effect --mount
        overlay_ok "$INIT_ROOT" || finish 'BLOCKED reason=init_overlay_verification_failed restart=not_requested'
    fi
fi
"$LINKER_BIN" --list "$source_lib" >"$LOGDIR/aidl-recovery-linker.txt" 2>&1 || finish 'BLOCKED reason=linker_dependency_resolution_failed'
# Shell-linker success is not proof of the HAL linker namespace.
mount_generation=$(cat "$LOGDIR/aidl-effect-mount.generation" 2>/dev/null)
activated_generation=$(cat "$LOGDIR/aidl-effect-mount.activated" 2>/dev/null)

work=$(mktemp -d "$LOGDIR/aidl-preflight.XXXXXX") || finish 'BLOCKED reason=preflight_directory_failed'
: >"$work/services"
: >"$work/handler"
for dir in /vendor/etc/init /odm/etc/init /system/etc/init /system_ext/etc/init /product/etc/init; do
    [ ! -d "$INIT_ROOT$dir" ] || find "$INIT_ROOT$dir" -maxdepth 2 -type f -name '*.rc'
done >"$work/rc-files"
if [ -n "$apex_config" ] && [ -d "$INIT_ROOT$exynos_apex/etc/init" ]; then
    find "$INIT_ROOT$exynos_apex/etc/init" -maxdepth 1 -type f -name '*.rc'
fi >>"$work/rc-files"
while IFS= read -r rc; do
    # Data-only parsing. Do not source, eval, or execute firmware file contents.
    awk '
    function flush() { if (name != "") print name, exe, user, override; name="" }
    { sub(/#.*/, "") }
    $1 == "service" { flush(); name=$2; exe=$3; user="root"; override=0; next }
    name != "" && $1 == "user" { user=$2 }
    name != "" && $1 == "override" { override=1 }
    /^[^ \t]/ && $1 != "" { flush() }
    END { flush() }
    ' "$rc" >>"$work/services"
    awk '
    { sub(/#.*/, ""); sub(/[ \t\r]+$/, "") }
    $1 == "on" && $2 == "property:sys.audio.restart.hal=1" {
        print "@handler"; active=1; if (NF != 2) print "@unsupported_condition"; next
    }
    # init uses section keywords, not indentation, to end an action.
    $1 == "on" || $1 == "service" || $1 == "import" { active=0; next }
    active && NF { $1=$1; print }
    ' "$rc" >>"$work/handler"
done <"$work/rc-files"
# Snapshot service liveness once, using the properties init itself exposes.
# This keeps the validator's decision consistent across all handler targets.
"$GETPROP_BIN" 2>/dev/null | awk -F '[][]' '
    $2 ~ /^init[.]svc[.]/ && $4 == "running" {
        sub(/^init[.]svc[.]/, "", $2)
        print $2
    }
' >"$work/live"
# Resolve only an unambiguous override declaration. Real init import order
# remains authoritative; the selected executable must match the live PID below.
# Multiple overrides and duplicate base declarations remain ambiguous.
awk '
    { count[$1]++; row[$1]=$0; if ($4 == 1) { overrides[$1]++; replacement[$1]=$0 } }
    END {
        for (name in count) {
            if (count[name] == 1) print row[name];
            else if (count[name] == 2 && overrides[name] == 1) print replacement[name];
            else print name, "AMBIGUOUS", "unknown", 0;
        }
    }
' "$work/services" >"$work/services.effective"
mv "$work/services.effective" "$work/services"
owner=$(awk -v exe="$owner_exe" '$2 == exe && $3 == "audioserver" { print $1 }' "$work/services")
case "$owner" in ''|*[!a-zA-Z0-9_.:-]*) finish 'BLOCKED reason=factory_init_service_not_unique' ;; esac
[ "$(awk -v svc="$owner" '$1 == svc { n++ } END { print n+0 }' "$work/services")" = 1 ] && running "$owner" || finish 'BLOCKED reason=factory_init_service_not_running'
[ "$(grep -c '^@handler$' "$work/handler")" = 1 ] || finish 'BLOCKED reason=firmware_handler_not_unique'
# Parse the firmware action as data only. Some init blocks mention legacy
# service names that are not declared in the loaded rc files; init treats
# those stop/start requests as unknown services, so they must not prevent
# validating the real, declared audio services in the same action.
awk -v owner="$owner" -v svcf="$work/services" -v livef="$work/live" '
function reject(reason) { if (!bad) bad=reason }
BEGIN {
    while ((getline line < svcf) > 0) {
        split(line, fields, " ")
        if (fields[1] != "") defined[fields[1]] = 1
    }
    while ((getline line < livef) > 0) if (line != "") live[line] = 1
}
$0 == "@handler" { next }
$0 == "@unsupported_condition" { reject("conditional_trigger"); next }
NF == 2 && $1 == "stop" {
    operations++
    if (operations > 48 || reset || started_phase || $2 !~ /^[a-zA-Z0-9_.:-]+$/) {
        reject("invalid_stop_sequence"); next
    }
    if (!($2 in defined)) next
    if ($2 !~ /^[a-zA-Z0-9_.:-]*audio[a-zA-Z0-9_.:-]*$/ || $2 == "audioserver") {
        reject("unsupported_action"); next
    }
    if ($2 in stopped || n >= 24) { reject("invalid_stop_sequence"); next }
    stopped[$2] = 1
    stops[++n] = $2
    if ($2 == owner) owns = 1
    next
}
NF == 2 && $1 == "start" {
    operations++
    started_phase = 1
    if (operations > 48 || reset || $2 !~ /^[a-zA-Z0-9_.:-]+$/) {
        reject("invalid_start_sequence"); next
    }
    if (!($2 in defined)) next
    if ($2 !~ /^[a-zA-Z0-9_.:-]*audio[a-zA-Z0-9_.:-]*$/ || $2 == "audioserver") {
        reject("unsupported_action"); next
    }
    if (!($2 in stopped)) { reject("start_without_stop"); next }
    if ($2 in started) { reject("duplicate_start"); next }
    started[$2] = 1
    if ($2 == owner) owns_started = 1
    next
}
NF == 3 && $1 == "setprop" && $2 == "sys.audio.restart.hal" && $3 == "0" {
    if (reset++ || n == 0) reject("invalid_property_reset")
    next
}
{ reject("unsupported_action") }
END {
    if (n == 0) reject("no_hal_stop")
    if (reset != 1) reject("missing_property_reset")
    if (!owns) reject("factory_not_targeted")
    if (!owns_started) reject("factory_not_restarted")
    for (i = 1; i <= n; i++) {
        service = stops[i]
        if ((service in live) && !(service in started)) reject("live_stop_not_restarted")
    }
    if (bad) { print bad; exit 1 }
    for (i = 1; i <= n; i++) print stops[i]
}
' "$work/handler" >"$work/handler-services" || {
    detail=$(cat "$work/handler-services" 2>/dev/null)
    case "$detail" in
        conditional_trigger|invalid_stop_sequence|invalid_start_sequence|invalid_property_reset|unsupported_action|no_hal_stop|missing_property_reset|factory_not_targeted|factory_not_restarted|live_stop_not_restarted|start_without_stop|duplicate_start) ;;
        *) detail=parse_error ;;
    esac
    finish "BLOCKED reason=firmware_handler_not_verified detail=$detail restart=not_requested"
}
: >"$work/targets"
while IFS= read -r service; do
    grep -Fxq "$service" "$work/live" || continue
    exe=$(awk -v svc="$service" '$1 == svc { print $2 }' "$work/services")
    if [ -z "$apex_config" ] || [ "$exe" != "$owner_exe" ]; then
        case "$exe" in /vendor/bin/*audio*|/odm/bin/*audio*|/system/bin/*audio*|/system_ext/bin/*audio*) ;; *) finish "BLOCKED reason=handler_target_not_verified service=$service" ;; esac
    fi
    pid=$(unique_pid "$exe") || finish "BLOCKED reason=handler_target_not_unique service=$service"
    [ "$(readlink "$PROC_ROOT/$pid/exe")" = "$exe" ] || finish 'BLOCKED reason=handler_executable_mismatch'
    printf '%s %s %s\n' "$service" "$exe" "$pid" >>"$work/targets"
done <"$work/handler-services"
[ -s "$work/targets" ] || finish 'BLOCKED reason=handler_has_no_running_targets'
snapshot before
if [ "$MODE" = --check ]; then
    [ -z "$apex_config" ] || mount_effect --check
    finish "PREFLIGHT factory_service=$owner sequence=firmware_stop_start restart=not_requested registration=unverified processing=unverified" 0
fi
native_diagnostics
if library_mapped "$before_pid" && [ "$mount_generation" = "$activated_generation" ] &&
    grep -q '^LDSPCTL:OK:ready=1:protocol=3:contexts=1:writable=1:' "$LOGDIR/aidl-recovery-probe.txt"; then
    # Upgrade an old guard only from a proven live, matching native context.
    # This consumes the current session without requesting another restart;
    # a later verified framework recreation can then recover normally.
    if [ ! -e "$LIFECYCLE_GUARD" ] && [ "$(cat "$GUARD" 2>/dev/null)" = "$boot_id" ]; then
        framework=$(framework_identity) || finish 'BLOCKED reason=framework_lifecycle_unavailable'
        printf '%s %s\n' "$boot_id" "$framework" >"$LIFECYCLE_GUARD" || finish 'BLOCKED reason=lifecycle_guard_write_failed'
    fi
    finish 'LOADED reason=native_context_already_ready restart=not_needed processing=unverified' 0
fi
# Allow policy activation to catch up with the existing ten-second scheduler.
count=0
while ! grep -q 'policy=typed_rules_refreshed' "$LOGDIR/native-control.status" 2>/dev/null; do
    [ "$MODE" = --auto-once ] && [ "$count" -lt 20 ] && ! grep -q '^BLOCKED ' "$LOGDIR/native-control.status" 2>/dev/null || finish 'BLOCKED reason=typed_policy_not_ready'
    count=$((count + 1)); "$SLEEP_BIN" 1
done
# HAL restarts must not re-arm recovery. Only a newer zygote AND its newer
# system_server qualify. There is no lifetime cap across verified soft reboots.
# Old guards without a trusted lifecycle record remain fail-closed on upgrade.
framework=$(framework_identity) || finish 'BLOCKED reason=framework_lifecycle_unavailable'
set -- $framework
zstart=$2; sstart=$4
recorded_boot=
if [ -f "$LIFECYCLE_GUARD" ]; then
    [ "$(wc -l <"$LIFECYCLE_GUARD" | tr -d ' ')" = 1 ] || finish 'BLOCKED reason=lifecycle_guard_invalid'
    read -r recorded_boot old_zpid old_zstart old_spid old_sstart extra <"$LIFECYCLE_GUARD"
    case "$recorded_boot" in ''|*[!a-zA-Z0-9-]*) finish 'BLOCKED reason=lifecycle_guard_invalid' ;; esac
    for number in "$old_zpid" "$old_zstart" "$old_spid" "$old_sstart"; do
        case "$number" in ''|*[!0-9]*) finish 'BLOCKED reason=lifecycle_guard_invalid' ;; esac
        [ "$number" -gt 0 ] 2>/dev/null || finish 'BLOCKED reason=lifecycle_guard_invalid'
    done
    [ -z "$extra" ] || finish 'BLOCKED reason=lifecycle_guard_invalid'
    if [ "$recorded_boot" = "$boot_id" ]; then
        awk -v z="$zstart" -v s="$sstart" -v oz="$old_zstart" -v os="$old_sstart" \
            'BEGIN { exit !(z > oz && s > os) }' || finish 'BLOCKED reason=reload_already_attempted_this_boot'
    fi
fi
if [ -f "$GUARD" ] && [ "$(cat "$GUARD")" = "$boot_id" ] && [ "$recorded_boot" != "$boot_id" ]; then
    finish 'BLOCKED reason=reload_already_attempted_this_boot'
fi
for guard in "$LOGDIR/audio-hal-reload-samsung.boot-id" "$LOGDIR/audio-hal-reload-retry.boot-id" "$LOGDIR/audio-hal-reload-auto.boot-id" "$LOGDIR/manual-audio-reload.boot-id"; do
    [ ! -f "$guard" ] || [ "$(cat "$guard")" != "$boot_id" ] || finish 'BLOCKED reason=reload_already_attempted_this_boot'
done
[ ! -f "$MODPATH/disable" ] && [ ! -f "$MODPATH/skip_mount" ] && [ ! -f "$MODPATH/.aidl-recovery-disabled" ] && [ ! -f "$MODPATH/.samsung-firmware-recovery-disabled" ] || finish 'BLOCKED reason=recovery_disabled_during_preflight'
[ "$(factory_pid)" = "$before_pid" ] || finish 'BLOCKED reason=audio_state_changed_during_preflight'
if [ -z "$apex_config" ]; then
    overlay_ok "$INIT_ROOT" || finish 'BLOCKED reason=audio_state_changed_during_preflight'
fi
while read -r service exe old_pid; do
    running "$service" && [ "$(unique_pid "$exe")" = "$old_pid" ] || finish 'BLOCKED reason=audio_state_changed_during_preflight'
done <"$work/targets"
case "$("$GETPROP_BIN" sys.audio.restart.hal)" in ''|0) ;; *) finish 'BLOCKED reason=firmware_reload_already_in_progress' ;; esac
if [ -n "$apex_config" ]; then
    [ "$(framework_identity)" = "$framework" ] || finish 'BLOCKED reason=framework_changed_during_preflight'
    [ "$(aidl_factory_pid)" = "$before_pid" ] &&
        [ "$PROC_ROOT/$before_pid/root$owner_exe" -ef "$INIT_ROOT$owner_exe" ] &&
        [ "$PROC_ROOT/$before_pid/root$exynos_apex/lib64/soundfx" -ef "$INIT_ROOT$exynos_apex/lib64/soundfx" ] &&
        [ "$PROC_ROOT/$before_pid/root$apex_config" -ef "$INIT_ROOT$apex_config" ] ||
        finish 'BLOCKED reason=exynos_apex_changed_during_preflight'
    mount_effect --mount
    overlay_ok "$INIT_ROOT" && overlay_ok "$PROC_ROOT/$before_pid/root" &&
        [ "$(aidl_factory_pid)" = "$before_pid" ] || finish 'BLOCKED reason=exynos_apex_overlay_not_visible restart=not_requested'
    case "$("$GETPROP_BIN" sys.audio.restart.hal)" in ''|0) ;; *) finish 'BLOCKED reason=firmware_reload_already_in_progress' ;; esac
    mount_generation=$(cat "$LOGDIR/aidl-effect-mount.generation" 2>/dev/null)
fi
[ "$(framework_identity)" = "$framework" ] || finish 'BLOCKED reason=framework_changed_during_preflight'
# Persist the consumed lifecycle before the legacy boot marker and request. A
# partial/failed write blocks rather than silently enabling another restart.
printf '%s %s\n' "$boot_id" "$framework" >"$LIFECYCLE_GUARD" || finish 'BLOCKED reason=lifecycle_guard_write_failed'
printf '%s\n' "$boot_id" >"$GUARD" || finish 'BLOCKED reason=guard_write_failed'
"$SETPROP_BIN" sys.audio.restart.hal 1 || finish 'BLOCKED reason=firmware_reload_request_failed'
count=0
while [ "$count" -lt 20 ]; do
    if reloaded && library_mapped "$current"; then break; fi
    count=$((count + 1)); "$SLEEP_BIN" 1
done
snapshot after
native_diagnostics
if [ "$count" -ge 20 ]; then
    if ldsp_diagnostics_enabled && ldsp_private_log "$LOGDIR/aidl-recovery-loader.txt"; then "$LOGCAT_BIN" -d -t 400 2>/dev/null | grep -iE 'lightningdsp|ldsp.control|EffectFactory|dlopen|CANNOT LINK|avc:.*denied' >"$LOGDIR/aidl-recovery-loader.txt"; fi
    finish 'BLOCKED reason=reload_or_library_mapping_not_observed registration=unverified processing=unverified'
fi
stable_pid=$current
count=0
# Observe beyond the reported five-second failure, without another request.
while [ "$count" -lt 6 ]; do
    "$SLEEP_BIN" 1
    if ! reloaded || [ "$current" != "$stable_pid" ] || ! library_mapped "$current"; then
        snapshot unstable
        native_diagnostics
        if ldsp_diagnostics_enabled && ldsp_private_log "$LOGDIR/aidl-recovery-loader.txt"; then "$LOGCAT_BIN" -d -t 400 2>/dev/null | grep -iE 'lightningdsp|ldsp.control|EffectFactory|dlopen|CANNOT LINK|avc:.*denied' >"$LOGDIR/aidl-recovery-loader.txt"; fi
        finish 'BLOCKED reason=audio_services_unstable_after_reload'
    fi
    count=$((count + 1))
done
[ "$(cat "$LOGDIR/aidl-effect-mount.generation" 2>/dev/null)" = "$mount_generation" ] || finish 'BLOCKED reason=effect_mount_changed_during_reload'
printf '%s\n' "$mount_generation" >"$LOGDIR/aidl-effect-mount.activated" || finish 'BLOCKED reason=mount_activation_record_failed'
native_diagnostics
finish "LOADED factory_service=$owner restart=firmware_once before_hal=$before_pid after_hal=$current registration=unverified processing=unverified" 0
