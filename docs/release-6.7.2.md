# LightningDSP 6.7.2-beta.9

This pre-release collects the module changes since 6.7.2-beta.2, including the
Android 14/15 native build, compatible legacy audio-host drivers, work-profile
processing, Fusion routing and updated app DSP controls. It is built in the
project's Android 17 environment with an Android 14/API 34 native minimum.

## Changes

### Module and app package
- Package the owner-signed root universal app **1.7.2/code 163** in module **6.7.2-beta.9/code 221**. The app source revision and APK identity are recorded in the candidate manifest.
- Keep the stable KernelSU update feed at **6.7.1/code 212**. This pre-release does not change the stable update channel.
- Retain the existing effect UUIDs, AIDL and legacy AELI entry points, ldsp.control service and protocol 3.

### Android 14/15 and audio-host compatibility
- Build the ARM64 native driver and ldspctl for Android 14/API 34 and later. Android 14 and 15 are supported; the native build is produced in the Android 17 environment.
- Include optional 32-bit and 64-bit legacy AELI drivers for compatible HIDL effect hosts. The installer selects a legacy driver only when the live host and ABI meet its checks; the primary ARM64 dual-entry driver remains the normal path.
- Keep the native control interface and effect identities unchanged. APK support for four app ABIs does not make the main audio driver universal.
- A successful mount or helper probe does not prove effect discovery, attachment or audible processing.

### Work profiles and Volume Manager
- Show work-profile apps in Volume Manager with a briefcase badge and separate per-app volume and DSP controls.
- Enable work-profile processing by default only when Android exposes an eligible profile. Preserve saved choices and keep the setting in Audio Processing.
- Keep personal and work app identities separate in Session and Fusion.

### Fusion and SystemUI
- Keep Fusion exclusions on the ordinary Android audio route while included apps use the virtual relay. The Android 17 AudioPolicy AIDL path supports a bounded list of up to 8,192 UID entries; this is a defensive transport bound, not an unlimited promise. Other Android versions retain their existing route.
- Carry forward the opt-in SystemUI volume-panel replacement, including initialization readiness, stock fallback, lock-screen handling and content-sized media expansion. The regular root Volume Manager remains available without the hook.
- Enable panel replacement by default only when Volume Manager is enabled, the live SystemUI hook is ready and no choice has been saved. Preserve explicit saved choices, including off.
- Keep the guarded KernelSU late-load recovery for the verified Exynos AIDL effects factory. It checks the live factory, namespace and configuration and only invokes a verified firmware handler. It does not restart audioserver directly or relax SELinux.
- Keep app-specific compatibility hooks away from SystemUI and System Framework.

### DSP and playback behavior
- Extend opt-in Extra Post Gain to +/-30 dB; the normal range remains +/-15 dB. Disabling the expanded range clamps the saved value, and non-finite inputs do not increase gain.
- Add a 0–100% Reverb intensity control backed by the DSP library. Changes are smoothed and do not reinitialize the preset or clear its tail.
- Preserve FIR update continuity and pending ASRC frames across variable callback sizes without pre-filling or enlarging the Fusion playback queue.
- Keep Session cleanup bounded while allowing eligible short system sounds to be discovered. New root installs use Session Mode on all supported Android versions; Include system sounds is off by default in Session and Fusion.

## Requirements and limitations

This is a root-only module. Its primary audio driver is ARM64. On KernelSU, use a mounting metamodule such as Magic Mount or NoMount. Device firmware, effect factory, root mounts and audio route can still affect behavior. Android 14/15 support does not guarantee every OEM audio host will load every entry point.

Static ELF checks and host tests do not prove effect discovery, attachment or audible processing on every device. Android 15 operation has been confirmed on one device; live-device validation remains pending beyond that limited matrix.

## Corrections in progress before stable 6.7.2

- We are investigating intermittent Fusion distortion with SBC Bluetooth audio. LDAC has been stable in the reports so far; the cause is not confirmed and this beta does not claim a fix.
- We are continuing work on the hooked SystemUI volume panel for Samsung One UI. It has been stable on the project's Pixel 10 Pro XL, but Samsung behavior still needs validation.
- We are investigating late-mounted audio APEX availability in temp-root environments. The guarded Exynos late-load path does not yet establish that this separate timing case is fixed.

This is a test pre-release. It does not replace stable 6.7.1 or advance the stable update feed.
