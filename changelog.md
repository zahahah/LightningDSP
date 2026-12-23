# LightningDSP 6.7.8

This update lets Fusion Mode release its audio capture route when nothing is playing. The ZIP includes [LightningDSP Manager 1.7.8](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.8). You only need the separate APK if you want to update the app on its own.

### Fusion Mode
- **Auto-suspend Fusion when idle** releases the capture route after 30 seconds without audio while the screen is off. Fusion starts again when the screen wakes, even before you unlock.
- Music that's already playing keeps Fusion active. Audio that starts while Fusion is suspended uses Android's normal audio route until the screen wakes.
- The option is on by default. Turn it off under **Audio Processing → Fusion Mode options** if you prefer to keep Fusion active. Global and Session Mode are unchanged.

The reporter on [issue #5](https://github.com/zahahah/LightningDSP/issues/5) confirmed that their OnePlus 15 enters deep sleep when Fusion is idle and that the effects return after unlocking. Thanks for testing!

### Installing
- Module **6.7.8 (232)** · Root app **1.7.8 (174)**. The ZIP contains the same signed root universal APK available separately. The audio driver and native helper are unchanged.
- Android 14/API 34 is the minimum supported version, with Android 17 as the development focus. Global and Session Mode on KernelSU need a compatible mounting metamodule; Fusion needs root only.
- The optional SystemUI panel requires a compatible Vector/LSPosed framework and its SystemUI scope. Legacy drivers are available for verified HIDL audio hosts. Device firmware determines which audio paths and hooks are available.

---

# LightningDSP 6.7.7

Here’s what changed since 6.7.6. The ZIP includes [LightningDSP Manager 1.7.7](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.7).

### SystemUI Volume Panel
- Improved hook initialization by identifying the main SystemUI process directly, while keeping auxiliary processes excluded.

### Installation
- The installer no longer waits indefinitely for the app update. Press Volume Down during the wait to continue installing the module.
- If needed, install the APK manually from `/sdcard/LightningDSP.apk`. Android may still finish an update that was already requested.
- Kept the existing confirmation for apps signed with a different key. Existing app data is not removed automatically.
- Fixed a Package Manager access issue in the installer without changing SELinux.

### Requirements
- Module **6.7.7 (231)** · Root app **1.7.7 (173)**. The ZIP contains the same signed root universal APK available separately.
- Android 14/API 34 is the minimum supported version, with Android 17 as the development focus. Global and Session Mode on KernelSU need a compatible mounting metamodule; Fusion needs root only.
- The optional SystemUI panel requires a compatible Vector/LSPosed framework and its SystemUI scope. Legacy drivers are available for verified HIDL audio hosts, including 32-bit hosts on 64-bit Android. Device firmware determines which audio paths and hooks are available.

---

# LightningDSP 6.7.6

Here’s what changed since 6.7.5. The ZIP includes [LightningDSP Manager 1.7.6](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.6). You only need the separate APK if you want to update the app on its own.

### Temporary-root audio recovery
- Detect a module activated after Android has completed boot, including temporary-root environments that do not set KernelSU's late-load flag.
- Verify the firmware's init service table and live service state before requesting the one-shot audio HAL reload. Firmware actions are parsed as data, not executed as scripts.
- Resolve declared audio service names even when legacy aliases are absent, while keeping the factory owner and restart action inside the existing safety checks.
- Fix the runtime helper integrity check so it uses the helper that remains installed after module cleanup.
- The recovery path was confirmed on OnePlus 15 / OxygenOS 16 with KernelSU temporary root, without a reboot or manual audio service restart.

### Audio host compatibility
- Select the verified 32-bit HIDL host across firmware variants on 64-bit Android.
- Keep the existing AIDL, HIDL, legacy driver, and native-control paths intact.

### Installing
- Module **6.7.6 (230)** · Root app **1.7.6 (172)**. The ZIP contains the same signed root universal APK published separately.
- Android 14/API 34 remains the minimum supported version, with Android 17 as the development focus. Global and Session Mode on KernelSU need a compatible mounting metamodule; Fusion needs root only.
- The optional SystemUI panel and Disable App Audio Focus need a compatible Vector/LSPosed framework and their respective scopes. Device firmware determines which audio paths and hooks are available.

---

# LightningDSP 6.7.5

Here’s what changed since 6.7.4. The ZIP includes [LightningDSP Manager 1.7.5](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.5). You only need the separate APK if you want to update the app on its own.

### Temporary-root hooks and Volume Manager
- Automatically recover inactive hooks after temporary root is granted, without needing to reopen LightningDSP. Recovery is limited to one attempt per boot when enabled.
- Use the root manager's supported soft-reboot command to reload the System Framework and SystemUI hooks. The app does not fall back to a full reboot.
- Keep the root-powered Volume Manager available while the optional SystemUI hook is inactive, including after SystemUI restarts.
- Keep the saved Disable App Audio Focus choice configurable while its System Framework hook is inactive, and show the hook state and recovery action in the app.
- Keep the work-profile app option below the media controls in Volume Manager settings.

### Installing
- Module **6.7.5 (229)** · Root app **1.7.5 (171)**. The ZIP contains the same signed root universal APK published separately.
- The ARM64 audio driver, `ldspctl`, effect UUIDs and native-control protocol are unchanged from 6.7.4.
- Android 14/API 34 remains the minimum supported version, with Android 17 as the development focus. Global and Session Mode on KernelSU need a compatible mounting metamodule; Fusion needs root only.
- The optional SystemUI panel and Disable App Audio Focus need a compatible Vector/LSPosed framework and their respective scopes. Legacy drivers are available for verified HIDL audio hosts, including 32-bit hosts on 64-bit Android.
- Device firmware determines which audio paths and hooks are available.

---

## v6.7.5-beta.1 (pre-release)

The beta tested the updated temporary-root hook recovery and Volume Manager behavior before this stable release. It carried the same ARM64 driver and native-control helper as 6.7.4.


Here’s what changed since 6.7.3. The ZIP includes [LightningDSP Manager 1.7.4](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.4). You only need the separate APK if you want to update the app on its own.

### Audio Processing
- New KernelSU installs still start in Session Mode when the driver is available. If no mounting metamodule is active on first launch, the app can start in Fusion Mode instead. Later launches keep the selected mode.
- Fusion has more playback headroom: normal mode ranges from 27 to 30 ms, while **Increase Fusion Buffer** starts at 30 ms and can rise to 80 ms. If the buffer underruns, it can increase by 3 ms in normal mode or 20 ms with the larger buffer. After 30 seconds without a new underrun, it steps down by 5 ms without crossing its minimum.
- Fusion processing and its controls do not depend on the HAL effect driver. Fusion still needs root, but it does not need a mounting metamodule.

### Volume Manager and temporary root
- The root-powered panel remains available while the optional SystemUI surface is not ready. The SystemUI hook is checked for live readiness before it replaces the stock panel.
- Temporary-root setups can show recovery actions for inactive hooks: restart SystemUI for the volume-panel hook, or request a soft reboot for Disable app audio focus. Automatic recovery is opt-in and limited to one attempt per boot.
- The app can distinguish missing root, an inactive KernelSU mounting metamodule, and an unavailable module or effect, with a relevant next step for each.

### Installing
- Module **6.7.4 (227)** · Root app **1.7.4 (169)**. The ZIP contains the same signed root APK published separately.
- The stable update feed accepts three-part version tags with or without a leading `v`; this release uses the usual `v` prefix.
- Android 14/API 34 remains the minimum supported version, with Android 17 as the development focus. Optional AELI legacy drivers are selected only for verified HIDL audio hosts, including 32-bit hosts on 64-bit Android.
- Global and Session Mode on KernelSU need a compatible mounting metamodule to load the driver. Fusion needs root only. The optional SystemUI replacement needs a compatible Vector/LSPosed framework and the SystemUI scope. Device firmware determines which audio paths and hooks are available.

## v6.7.3

Here’s what’s new since 6.7.1. The ZIP includes [LightningDSP Manager 1.7.3](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.3). You only need the separate APK if you want to update the app on its own.

### Android support
- LightningDSP is developed on Android 17 and now supports Android 14 and newer. The ARM64 driver and native control helper are built for Android 14/API 34 and later.
- The installer can pick a matching legacy effects driver for verified HIDL audio hosts, including 32-bit hosts on 64-bit Android. There’s also a targeted path for Samsung Exynos AIDL factories that load effects from the audio APEX during late load.

### Audio Processing
- New root installs start in **Session Mode**. **Include system sounds** starts off in Session and Fusion. Updates keep your saved settings.
- Session handles effect attachment and inactive sessions more reliably, including short eligible sounds when system sounds are enabled.
- Fusion uses a smaller adaptive playback buffer. Turn on **Increase Fusion Buffer** if you hear audio cuts and don’t mind extra delay. Android 17 on ARM64 supports larger per-app exclusion lists without restarting the relay.
- Headset play/pause in Fusion pauses one playing app per press and resumes the last paused app when none are playing. It doesn’t need a System Framework media-key hook.

### Volume Manager and work profiles
- Work apps show a briefcase badge and get their own volume and DSP controls in Session and Fusion. **Process work profile audio** is in Audio Processing; **Show work profile apps** is in Volume Manager settings.
- The regular volume panel works with root alone. The optional SystemUI replacement works from the lock screen and notification shade, expands with its controls and lets taps outside dismiss it. It defaults on when Volume Manager is enabled and the hook is ready, unless you’ve already saved a choice.
- Tap the LightningDSP icon on the floating panel to reveal DSP controls. Toggle DSP or individual effects, long-press an effect to choose what the intensity slider controls, and drag effect buttons in edit mode to change their order.
- The optional hooks use libxposed API 102, with API 101 as the minimum.

### DSP controls
- Reverb / Virtual Room now has a 0–100% intensity control, available from the volume panel too. Changes are smoothed without cutting the reverb tail.
- **Extra Post Gain** lets you go from ±15 dB to ±30 dB. Turning the option off brings out-of-range values back to the normal range.

### Installing
- Stable update checks accept three-part release tags with or without a leading `v`. This release uses the usual `v` prefix.
- Module **6.7.3 (224)** · Root app **1.7.3 (165)**. The separate APK and the one inside the ZIP are identical and use the same signing key as 1.7.1.
- On KernelSU, use a mounting metamodule such as Magic Mount or NoMount. The optional SystemUI replacement needs a compatible Vector/LSPosed framework and the SystemUI scope. Device firmware determines which audio paths and hooks are available.
- If you’re coming from an older JamesDSP module and app, export your presets first. LightningDSP doesn’t migrate JamesDSP’s private app data.

### v6.7.2-beta.6 (pre-release)
- Embed signed app 1.7.2/code 156, fixing a crash caused by the Reverb intensity slider's `%` label.
- Keep native driver/helper artifacts unchanged from beta.5; this is an app and packaging update only.

### v6.7.2-beta.5 (pre-release)

* Rebuild the ARM64 effect driver and `ldspctl` for an Android 14/API 34 minimum; statically reject Binder NDK imports newer than API 34. Device runtime validation on Android 14/15 remains pending.
* Add a Reverb / Virtual Room intensity slider backed by the DSP library. It ranges from dry (0%) to the existing preset output (100%), with smooth changes that preserve the reverb tail.
* Fix the opt-in Extra Post Gain path so values reach +/-30 dB in the DSP; normal range remains +/-15 dB and disabling expansion clamps saved values.
* Default fresh root installs to Global Mode on Android 14/15 while preserving saved modes. Keep Fusion selectable and explain its per-app control, stability benefit and possible added delay.
* Keep SBC Bluetooth distortion in Fusion, Samsung One UI SystemUI panel instability, and late APEX availability in temp-root under investigation before stable.

### v6.7.2-beta.2 (pre-release)

* Include the owner-signed root universal app **1.7.2/code 152** in module **6.7.2-beta.2/code 214**. Enable work-profile DSP by default only when Android exposes an eligible profile; preserve saved user choices.
* Improve work-profile routing and per-app DSP behavior in Session and Fusion. Improve the optional SystemUI volume replacement across initialization, expansion, lock-screen, touch pass-through and wake/unlock transitions.
* On 64-bit ARM64 Android 17/API 37, allow large Fusion UID exclusion lists through guarded direct AudioPolicyService AIDL rule updates while preserving the relay. This path has a defensive 8,192-UID transport bound; other Android versions retain the existing AudioPolicy route.
* Add a guarded KernelSU late-load path for the verified Samsung Exynos AIDL effects factory, which may load its effect library from the audio APEX. Keep the normal boot path and firmware reload safeguards unchanged.
* The module remains root-only with an ARM64 audio driver. Work-profile routing requires an eligible Android package inventory. SystemUI replacement requires its Vector/LSPosed hook; stock controls remain the fallback.
* The driver and `ldspctl` helper are unchanged from 6.7.1 and require Android 16/API 36 or newer. SBC distortion with some Bluetooth headsets in Fusion, Samsung One UI SystemUI panel instability, and late APEX availability in temp-root remain open before stable. See `docs/release-6.7.2.md` for scope and limitations.

### v6.7.1 (LightningDSP stable)

* Bring the pre-release profile and preset fixes into stable, including reliable profile reconciliation after output changes, secure Android-compatible preset parsing, atomic saves, script restoration and isolation between interrupted imports.
* Add **Fusion Mode**, a virtual audio output with a local DSP relay and per-app effect exclusions. Keep Global Mode and Session Mode separate. New root installs enable Fusion, Volume Manager, per-app DSP controls and media buttons; existing preferences are preserved.
* Improve Global/Session coverage for additional mixers, extended AudioFlinger layouts, mono voice messages, simultaneous media, eligible system sounds, stale-session cleanup and first-buffer readiness. Tighten active-app reporting and session ownership.
* Add tested FAST-audio compatibility paths for **Bannerlator, Eden, NetherSX2, ARMSX2 and RetroArch**, using opt-in Vector/LSPosed hooks for eligible AAudio, OpenSL ES, DirectAudio and Oboe paths. Arbitrary FAST/RAW tracks are not directly processed by the driver. JL Mod short-sound/custom-soundbank behavior remains unresolved.
* Improve Fusion relay latency and resource use with bounded buffering, local processing, safer recovery and in-place per-app/effect updates. Fusion's virtual capture/playback route can still add latency.
* Expand Volume Manager with per-app DSP controls, media play/pause, pause-only three-minute retention, edit cancel, working mute, collapsible inactive apps, separate hide scopes, theme/layout fixes and more reliable Samsung/KDE Connect volume-panel recovery.
* Add the stable module update prompt and opt-out, KernelSU update feed, and default-off diagnostic mode. Keep detailed diagnostics local and gated while preserving essential safety/error reporting.
* Include the owner-signed universal root app **1.7.1/code 145** in module **6.7.1/code 212**. The ARM64 native driver and `ldspctl` helper are unchanged from 6.7.

### v6.7.1-beta-6

* Add default-off **Enable diagnostic mode** under Settings > Miscellaneous. Detailed app, Fusion relay and scoped-hook logging requires opt-in; warnings, errors and functional control/status messages remain available.
* Remove raw root-command arguments and native pointer values from diagnostic messages. Keep logs local, with no audio recordings or automatic upload.
* Gate module shell tracing and optional recovery dumps, with private log permissions. Preserve readiness probe receipts and all recovery/mount safety observations.
* Include the owner-signed root universal app 1.7.1-beta-6/code 144; module code 211. Native HAL driver/helper and the stable update feed remain unchanged.

### v6.7.1-beta-5

* Integrate Fusion Mode with a bounded local-DSP virtual audio relay, per-app DSP exclusions, and latency/buffer recovery improvements. Preserve separate Global and Session modes and scoped emulator compatibility.
* Improve Samsung/remote volume interoperability, session ownership and notification app reporting. Keep native module driver/helper unchanged.
* Group Audio Processing settings, add a theme-aware vector shortcut, fix per-app DSP button visibility and simplify persistent status notifications.
* Default new root installs to Fusion, Volume Manager, per-app DSP and media controls without replacing saved choices. Add main-branch signed universal APK and verified module Actions artifacts.
* Package app 1.7.1-beta-5/code 143 with module code 210. Stable update feed remains on the existing stable release; no automatic new release publication.

### v6.7.1-beta-4

* Include the signed root universal app 1.7.1-beta-4/code 104; module code 183.
* Cover eligible playback sessions outside the mixer hosting Global Mode, without
  forcing all audio through one output. Improve Session Mode coverage too.
* Keep verified supplemental effects attached across supported background and
  pause transitions, reject stale scans, and avoid duplicate global/session effects.
* Improve recognition of extended AudioFlinger layouts, reduced-buffer normal
  tracks, and mono voice-message playback, including simultaneous WhatsApp and
  music playback.
* Add opt-in Xposed compatibility support for emulators that request FAST audio
  (confirmed working by testers with Bannerlator, Eden and NetherSX2). Selected
  apps can request compatible AAudio, OpenSL ES or DirectAudio paths; this does
  not make the driver process arbitrary FAST tracks directly. Select affected
  apps in Vector/LSPosed and restart them. Latency can increase.
* Improve DuckStation coverage through supplemental session effects, independently
  of the optional Xposed compatibility hook.
* Add Volume Manager edit cancellation, separate hiding from the floating panel
  and manager, working edit-mode mute, collapsible inactive apps, and correctly
  positioned app menus.
* Add optional per-app play/pause for exposed media sessions and root-assisted
  notification-listener access. Keep a paused floating-panel row for three minutes
  only after a pause from the manager; resuming playback cancels that retention.
* Add per-app DSP power controls for Session Mode, optional always-visible buttons,
  clearer light-theme states, themed media buttons, and improved floating-panel
  spacing and LightningDSP card alignment.
* Preserve the profile and preset fixes from beta 1, beta 2 and beta 3. Keep the
  matched native driver/helper, SELinux policy, mount and recovery behavior unchanged.
* Stable module 6.7 and app 1.7 remain the latest stable releases. The universal APK
  includes multiple app ABIs; the bundled native effect driver is still ARM64.

### v6.7.1-focused-session-test-38 (Actions-only Session Mode startup fix)

* Keep new positive-session AudioEffects bypassed until a complete DSP preference state has been written, preventing first buffers from entering a partially configured engine. Remove duplicate initial sync scheduling.
* Deduplicate app names in the service notification while preserving independent session effects and session ownership. The native driver/helper and Global Mode path are unchanged. Includes signed root universal app 1.7.1-focused-session-test-36/code 125; module code 205.
* Root unit tests: 550 passed, 0 failed, 0 skipped; rootless/plugin Kotlin compilation and signed universal APK verification passed. JL Mod/Spotify audio startup and runtime stability still need device testing. A separate pstore review found kernel OOM/deadlock evidence but could not attribute the memory-heavy root `grep` process to LightningDSP. Actions artifact only, not a prerelease.

### v6.7.1-focused-session-test-37 (Actions-only Session Mode option)

* Add the default-off **Keep effects ready** option directly below Media session scanning. In Session Mode it retains already-known app sessions while the app is focused or exposes active media controls; it is not limited to AAudio compatibility or Vector-selected apps.
* Usage Access is granted through root when required. Per-app DSP controls remain enforced; no session IDs are fabricated. Global Mode and the native driver/helper are unchanged. Signed root universal app 1.7.1-focused-session-test-35/code 124; module code 204.
* Root unit tests: 545 passed, 0 failed, 0 skipped; rootless/plugin main Kotlin compilation and signed universal APK verification passed. Focus/media discovery and cleanup behavior, battery impact, and audible continuity still need device testing. Actions artifact only, not a prerelease.

### v6.7.1-focused-session-test-36 (Actions-only Session Mode focused-session fix)

* Include signed root universal app 1.7.1-focused-session-test-34/code 123. Make the Vector compatibility provider queryable without broad package permissions, and isolate focus/owner lease reports from potentially blocked stream preparation.
* In Session Mode, report verified focused-session retention in Audio processing active while preserving playback visibility and per-app DSP gates. Global Mode and the native driver/helper are unchanged. Root app unit tests passed; runtime provider resolution, JL Mod session timing, notification visibility and audible continuity still require device testing. Module code 203.

### v6.7.1-focused-session-test-35 (Actions-only Session Mode experiment)

* Add opt-in focused-window retention for a verified unified AAudio session in Session Mode, with actual playback reporting separate. Fix the Binder acknowledgement that previously could not verify caller PID.
* Correctly scoped to selected compatibility apps and existing sessions; Global Mode remains separate. Session disappearance, window-focus changes and audible short-sound continuity need device validation. Root universal app 1.7.1-focused-session-test-33/code 122; module code 202. Driver/helper unchanged.

### v6.7.1-unified-session-test-34 (Actions-only AAudio session experiment)

* Retain the Session Mode effect of an independently verified, explicitly opted-in unified AAudio session between short sounds while its process lease and player record remain valid. Keep actual playback reporting separate; preserve Global Mode safeguards.
* Add bounded process identity proof, lease renewal and cleanup; retain existing native DSP and helper. First sound after a completely absent player or service restart, Binder runtime lifecycle, and audible glitch-free playback remain unverified. Root universal app 1.7.1-unified-session-test-32/code 121; module code 201.

### v6.7.1-samsung-volume-test-33 (Actions-only One UI experiment)

* Recognize the One UI volume controller class from PR #1 and restrict the hook to Samsung devices. Respect the foreground app volume-button bypass and keep existing journal sync error handling.
* Rapid foreground transitions and Samsung runtime behavior remain unverified. Includes signed root universal app 1.7.1-samsung-volume-test-31/code 120; module code 200. Driver/helper unchanged.

### v6.7.1-armsx2-audio-test-32 (Actions-only static Oboe AAudio compatibility)

* Include signed root universal app 1.7.1-armsx2-audio-test-30/code 119; module code 199.
* Extend the opt-in AAudio compatibility resolver allowlist to ARMSX2's `libemucore_4k.so` and `libemucore_16k.so`. ARMSX2 statically links Oboe into these libraries, and Oboe resolves low-latency AAudio functions through `dlsym`; the existing hook previously watched only standalone `liboboe.so` and the known JL Mod soundfont DSOs.
* AAudio/GOT sanitizer host tests, 522 root unit tests, and root universal release assembly/signing passed. ARMSX2 device routing and audible DSP remain unverified. Driver/helper unchanged. Actions artifact only; not a prerelease.

### v6.7.1-samsung-volume-test-31 (Actions-only Samsung volume panel workaround)

* Include signed root universal app 1.7.1-samsung-volume-test-29/code 118; module code 198.
* Add a SystemUI-scoped One UI hook that clears only `FLAG_SHOW_UI` from the Samsung volume callback while the root Volume Manager overlay is enabled. A six-second lease is refreshed by the root bridge and cleared on shutdown, so a stopped bridge restores native panel behavior automatically.
* Root app tests and release build passed; module host tests and packaging checks passed. Samsung device runtime, SystemUI scope activation, and method resolution remain unverified. Driver/helper unchanged. Actions artifact only; not a prerelease.

### v6.7.1-mixers-test-30 (Actions-only AAudio loaded-library discovery fix)

* Include signed root universal app 1.7.1-mixers-test-28/code 117; module code 197.
* Sweep app-local DSOs already loaded before the Vector/LSPosed linker callback, then retry discovery every two seconds until AAudio imports are rebound. Keep this off the real-time audio path and distinguish AAudio readiness from OpenSL readiness.
* Host regressions, root unit tests, and four-ABI release compilation passed. JL Mod short-sound behavior and glitch-free playback are not yet device-verified; the phone was disconnected. Native driver/helper unchanged. Actions artifact only, not a prerelease.

### v6.7.1-mixers-test-29 (Actions-only AAudio default-session coverage fix)

* Include signed root universal app 1.7.1-mixers-test-27/code 116; module code 196.
* Recognize AAudio's default `SESSION_ID_NONE` even when an app never calls
  `setSessionId`, enabling the opt-in session-reuse path for those streams.
* Keep legacy pre-start allocation unchanged while the reuse option is off.
  Host regression, root tests and all-ABI native compilation passed; device
  audio and JL Mod behavior remain unverified. Actions artifact only.

### v6.7.1-mixers-test-28 (Actions-only AAudio session reuse experiment)

* Include signed root universal app 1.7.1-mixers-test-26/code 115; module code 195.
* Add a separate, default-off AAudio session reuse option for selected
  Vector/LSPosed compatibility apps. Reuse the first successful allocated
  session for later streams that request no session, so short sounds can keep
  the same effect chain instead of repeatedly preparing a new one.
* Preserve explicit app session IDs and retry once with the original request
  when reuse fails. Existing AAudio compatibility remains separately required.
* Host tests and all-ABI release assembly passed. Device audio, latency and
  JL Mod stability remain unverified. Driver/helper unchanged; Actions artifact
  only, not a prerelease.

### v6.7.1-mixers-test-7 (Actions-only Session Mode coverage experiment)

* Include root app 1.7.1-mixers-test-7/code 92; module code 173.
* Extend conservative supplemental session coverage to Session Mode when
  Global Mode is off, including duplicate-session reservation and live
  session-zero fencing when applicable.
* Keep native driver and helper unchanged. Device playback and the reduced
  attachment onset latency remain unverified; no release is published.

### v6.7.1-mixers-test-6 (Actions-only voice-message coverage fix)

* Include root app 1.7.1-mixers-test-6/code 91; module code 172.
* Match the observed mono WhatsApp voice-message client using its
  AudioAttributes flag field; other unknown combinations remain excluded.
* Device playback remains unverified. Native driver and helper unchanged;
  no release is published.

### v6.7.1-mixers-test-5 (Actions-only mono session experiment)

* Include root app 1.7.1-mixers-test-5/code 90; module code 171.
* Extend supplemental coverage for the verified mono voice-message playback
  profile while retaining strict guards for other unknown flags and usages.
* Device playback remains unverified. Native driver and helper remain unchanged;
  no release is published.

### v6.7.1-mixers-test-4 (Actions-only transition experiment)

* Include root app 1.7.1-mixers-test-4/code 89; module code 170.
* Preserve verified supplemental sessions through supported pause transitions and
  avoid creating new effects from unstable topology snapshots.
* Device playback and transition overlap remain unverified. Native driver and
  helper remain unchanged; no release is published.

### v6.7.1-mixers-test-3 (Actions-only background session experiment)

* Include root app 1.7.1-mixers-test-3/code 88; module code 169.
* Keep eligible supplemental effects attached across inactive playback when
  their session and output remain verified, and align Global/Session wording.
* Runtime behavior and transition overlap remain device-unverified. Native
  driver and helper remain unchanged; no release is published.

### v6.7.1-mixers-test-2 (Actions-only hybrid coverage experiment)

* Include root app 1.7.1-mixers-test-2/code 87; module code 168.
* Improve mixer-track diagnostics and compatibility with Android dump layouts.
* Runtime behavior, including transient effects during output migration, remains
  unverified on device. Driver and helper are unchanged; no release is published.

### v6.7.1-mixers-test-1 (Actions-only hybrid coverage experiment)

* Include root app 1.7.1-mixers-test-1/code 86; module code 167.
* Add a default-on Global-only option to supplement compatible playback
  sessions on mixers that do not contain the Global effect.
* Preserve the existing Global attachment; do not force apps onto one output
  or recreate the Global effect to chase playback.
* Quiesce ambiguous unscoped native commands before supplemental attachment,
  and use each AudioEffect endpoint while multiple contexts are managed.
* Preserve beta-3 profile/preset reconciliation and reuse the driver/helper.
* Experimental and device-unverified. The framework STOPPING/orphan transition
  window has not been proven free of overlapping processing. No stable or
  prerelease is published.

### v6.7.1-beta-3 (device profiles and preset state isolation)

* Include root app 1.7.1-beta-3/code 85; module code 166.
* Keep the beta-1 device-profile reconciliation and beta-2 Android XML, storage,
  atomic-save and preset import fixes together.
* Prevent an interrupted preset load from leaving extracted DSP settings that
  contaminate the next preset or device profile. Isolate each load and clean up
  its temporary files on success or failure.
* Save loaded preference values instead of relying on XML files whose disk
  writes may still be pending. Preserve disabled effects and default namespaces.
* Stop a profile switch if its outgoing settings cannot be saved, and do not
  overwrite an existing destination profile when the active marker is missing.
* Reuse the native driver and helper unchanged. No DuckStation routing changes
  are included. Device-specific reboot, routing and audible behavior still need
  runtime verification.

### v6.7.1-beta-2 (preset storage and save safety)

* Include root app 1.7.1-beta-2/code 84; module code 165.
* Reissue beta-2 with Android-compatible XML preset parsing, rejecting DOCTYPE and external entities without unsupported Xerces features.
* Create the public /sdcard/LightningDSP/Presets folder during installation; app-private libraries remain separate.
* Initialize all app-private effect libraries, including Presets, and create missing
  import directories. Public module examples are not the app's live preset library.
* Write presets to a temporary archive and atomically replace the destination only
  after completion. Keep the previous preset if writing fails, and report the save stage.
* Include default DSP namespaces when saving an untouched configuration; reject
  preset archives that contain no DSP settings instead of reporting false success.
* Restore embedded Live Programmable DSP scripts from the extracted archive path.
* Reuse native driver/helper unchanged. No broad storage permission grants are added.
* 299 root tests and rootless/plugin release Kotlin compilation passed. The specific
  reported device/storage failure still requires runtime verification.

### v6.7.1-beta-1 (device profile reconciliation)

* Reissue beta-1 with app 1.7.1-beta-1/code 82 and module code 163.
* Treat the selected device profile as the desired state for every DSP effect,
  including effects disabled in that profile.
* Serialize profile replacement against DSP preference application and reject
  queued work from older profile generations, including obsolete native fallbacks.
* Reapply the complete current state when an AudioEffect is recreated or regains
  control. Binder publication no longer bypasses endpoint health checks; idle
  audio alone is not treated as a failed context.
* Remove the earlier EQ-only workaround: native FIR and legacy EQ enable control
  the same stage, not separate processing paths.
* Keep startup route reconciliation, SharedPreferences profile loading and
  bounded retries of failed namespace updates. Native driver/helper are unchanged.
* Build the included APK from LightningDSP-App master commit
  `5f4e8e948e30c05f6c893a91dfab192aff6fe598`.
* 287 root tests and rootless/plugin Kotlin compilation passed. Physical-device
  validation of reboot, route changes and audible output remains pending.

### v6.7 (LightningDSP stable)

* Rebrand the maintained JamesDSP-based module and root app as LightningDSP while preserving credits, licenses, and the Classic 6.6 archives.
* Bundle the signed LightningDSP app 1.7/code 78 with the integrated opt-in Volume Manager, per-app controls, recent apps, floating panel, backups, and optional Xposed-gated audio-focus control.
* Keep the existing dual-entry AIDL/legacy native driver and ldsp.control helper unchanged; the app continues to use AudioEffect fallback for controls outside the native contract.
* Migrate the old module and package only during an explicit flash, with the existing signature-mismatch confirmation for same-package updates.
* Start the app background service after boot and user unlock without conflating it with guarded late-load audio recovery.

### v6.7-beta-5 (playback recovery and prompt startup)

* Bundle the updated owner-signed LightningDSP 1.7-beta-8/code 77 root APK,
  built from committed app source for the matching app prerelease.
* Keep recently active apps visible in a separate Recent mixer group, and keep
  active playback visible even when its volume is zero or its player handle is
  not writable.
* Verify prior playback-owner process identities before clearing cleanup state
  after framework restarts; ambiguous evidence keeps the manager safely blocked.
* Use root to grant overlay access where the firmware allows it, and include the
  optional Vector/Xposed Audio Focus hook. Keep its switch gated on a live,
  PID-verified System Framework hook; a saved preference alone has no effect.
* Start the existing DSP app service promptly after boot and user unlock, with
  bounded retries for transient failures. Preserve guarded late-load recovery.
* Reuse the validated native driver and helper unchanged. No native rebuild.
* Host tests, root release build, APK signature and package checks passed.
  Audio processing and this module package have not been revalidated on-device.

### v6.7-beta-4 (mixer profiles and effect-control update)

* Include the exact owner-signed LightningDSP 1.7-beta-7/code 76 APK from the
  matching app prerelease. The ARM64 native driver and helper are unchanged.
* Add named per-app volume profiles, with create, select and rename actions.
  Profile-specific volume, mute and balance choices are saved as the user edits.
* Separate the LightningDSP Volume Manager enable switch from the global DSP
  power control, and make the manager's boot-start option enabled by default
  when the manager is first enabled.
* Keep app-effect sliders attached to their selected effect parameter; update
  the main effect controls from saved values instead of falling back to
  post-gain. Preserve existing AudioEffect parameter transport.
* Refine mixer ordering, stream groups, footer controls, floating-panel
  interactions, theme presentation, settings and profile persistence.
* Preserve the existing native driver/helper pair, control protocol 3,
  algorithms, UUIDs, migration and guarded Audio HAL recovery. This is an app
  and module integration update, not a native rebuild.
* Verify local host tests, shell syntax, package provenance, APK identity and
  release checksums. Native audio discovery and processing remain device-specific.

### v6.7-beta-3 (mixer organization and background startup prerelease)

* Include the exact owner-signed LightningDSP 1.7-beta-6/code 75 APK from the
  app prerelease. The ARM64 native driver and matching helper are unchanged.
* Add edit-mode dragging for app/stream rows, horizontal DSP button ordering,
  a shared Active/Inactive order, and Pin/Unpin with pinned-first ordering.
* Include portable mixer settings and per-app rules in full app backups.
* Refine grouped stream controls, optional tap-to-expand Media, neutral app
  tracks and a blue DSP track in both themes with an optional monochrome bar.
* Add a manager power footer, move the floating shortcut to its right, and
  reorganize settings in a wider dialog capped at 80% of app height.
* Wait 3.3 seconds after interaction before the existing 0.5-second panel fade.
* Correct root volume-button adjustment registration, notification status
  icons and page destinations, and return navigation.
* Start the existing app service silently on boot and after the module's
  ten-second activation delay. Verified late-load startup follows the existing
  guarded recovery. Never open the UI or force saved enable settings on.
* Move Extra Post Gain to Audio processing and update project links/credits.
* Keep native algorithms, UUIDs, protocol 3, migration and recovery safeguards.
  Background startup and firmware-specific controls still need fresh runtime checks.

### v6.7-beta-2 (integrated volume manager prerelease)

* Added per-app volume manager inspired in VolumeManager app.
* Bundle the owner-signed LightningDSP 1.7-beta-3/code 72 root app, identical to
  the standalone app prerelease. Enable the built-in mixer from the top-right
  button instead of connecting a separate app through the old API option.
* Include per-app volume, mute, stereo balance, visibility settings, system-app
  filtering and full-panel search, plus independent per-app and DSP-card toggles.
* Add light/dark/system floating themes, compact DSP buttons with corrected
  names and abbreviations, aligned post-gain and theme-aware volume tracks.
* Keep the panel visible during interaction, then wait 2.5 seconds before a
  0.5-second fade-out. Opening LightningDSP alone does not open the panel.
* Retain the app's root-backed ringer, vibration and Do Not Disturb controls
  without automatically granting a persistent Modes permission.
* Preserve the native driver/helper pair, control protocol 3, DSP algorithms,
  migration and guarded recovery. This is app integration, not a native rebuild.
* Updated layout, firmware-specific Modes behavior and the new module bundle
  still need fresh device validation.

### v6.7-beta-1 (LightningDSP rebrand prerelease)

* Start the 6.7 beta series as LightningDSP, previously JamesDSP. Preserve the
  original JamesDSP lineage, contributor credits and licenses.
* Include the blue app theme and launcher icon, root package `com.lightning.dsp`
  (1.6.18/code 63), module `ainur_lightningdsp`, library `lightningdsplib.so`,
  helper `ldspctl` and global `ldsp.control` service as a matched bundle.
* Keep the existing DSP effects, effect UUIDs, dual AIDL/legacy entrypoints,
  protocol 3 and guarded late-load recovery. This version change does not
  rebuild the current app or native artifacts or establish new device support.
* Include the opt-in Extra Post Gain setting for +/-30 dB, off by default with
  the warning "Use it cautiously". The normal range remains +/-15 dB.
* During module flash, identity-check and remove the old `ainur_jamesdsp` module
  and remove the old `james.dsp` package before installing the rebranded app.
  Private data from the old app is not migrated; export important presets first.
* Align documentation with that migration and verify/package LightningDSP in CI.
  The stable JamesDSP 6.6 release remains separate and available.

### v6.6-beta-6.5-soundstage (experimental prerelease)

* Keep centred voices and bass at unity while adjusting stereo side width.
  The existing 30..75 controls now span a gentler 0.8..1.25x side width,
  replacing beta 6.4's exaggerated centre attenuation. Width 50 stays bypass.
* Keep the frequency-independent, stateless Soundstage path. No new crossover,
  delay or virtual surround is added. Centre level can sound louder than 6.4;
  start at a comfortable volume when comparing.
* Prepare finite -30..+30 dB post-gain support in the DSP, legacy parameter,
  global control and matching helper. The APK and its +/-15 dB UI are unchanged;
  an explicit extended-range app option will follow separately. Positive boost
  still reaches the existing limiter and is not guaranteed output loudness.
* Add centre/hard-pan regressions and extended gain boundary checks. Preserve
  AIDL/legacy loading, control protocol, other effects and scheduler recovery.
  Host verification does not replace listening on the target device.

### v6.6-beta-6.4-soundstage (experimental prerelease)

* Replace Soundstage's fast nonlinear multiband centre extraction with a
  frequency-independent linear mid/side matrix, addressing spectral components
  reproduced by bass-plus-treble host tests without other effects or clipping.
* Preserve the existing width controls and pure-mid/pure-side gain curves.
  Width 50 is now an exact, zero-latency bypass; arbitrary stereo output is
  intentionally different from the previous nonlinear effect.
* Remove Soundstage filterbank/envelope work from the callback. Generic
  filterbank users, the other effects, scheduler watcher and APK are unchanged.
* Add spectral, neutral-bypass, bounded-parameter and matrix regression tests.
  The frozen legacy algorithm must fail the spectral gate. Host measurements
  are not a substitute for listening to this new build on Android.

### v6.6-beta-6.3-dsp-scheduler (experimental prerelease)

* Apply the vendor's `RealtimePerformance` profile to the LightningDSP processing
  thread only when the vendor profile is a single, verified task-group mapping
  to its own `ta` scheduler group. Generic AOSP `cpu/rt` behavior and unknown
  vendor profiles are explicitly skipped.
* Watch for the effect thread across late creation and HAL lifecycle changes;
  only threads named `James Audio DS` currently in `fg` are eligible. No core
  pinning, FIFO policy, governor changes, HAL restart, or audio-quality change.
* Include bounded FFT-head selection for eligible short/medium stereo FIRs,
  matrix-kernel iteration cleanup, and Soundstage block-call consolidation.
  Reverb vectorization was rejected after exact state and timing tests failed.
* Host strict/fast/sanitizer response tests passed. Pixel live playback showed
  no audible interference during a temporary one-minute profile test, then the
  original group was restored. This is promising device evidence, not a claim
  that all devices or workloads are glitch-free.

### v6.6-beta-5.3

* Include the Pixel branch's soft-reboot lifecycle guard changes.
* Stop treating a missing AIDL factory listing in the installer as definitive
  incompatibility. Stage the shipped ARM64 AIDL candidate with an explicit
  warning and transport diagnostic instead of aborting or selecting an absent
  legacy payload.
* Keep ABI, artifact integrity and runtime loading/recovery checks. No HIDL
  adapter, driver rebuild or compatibility guarantee is added.

### v6.6-beta-5-pixel-test

* Bring the Pixel integration branch up to the reported-working Samsung test2
  baseline, preserving that Samsung branch and release.
* Allow one audited late-load recovery per verified Android framework session,
  rather than exhausting recovery for the whole kernel boot. Repeated soft
  reboots have no global attempt cap; HAL-only restarts and repeated Retry taps
  do not re-arm the guard.
* Preserve failed-request guards and recheck framework identity before recovery.
  An old AIDL guard can be seeded without a restart only from a matching mapped
  driver with a ready native context and no pending mount generation.
* Keep the signed app, v5 driver and helper unchanged. The Pixel's authorized
  recovery restored registration and processing; ten repeated soft reboots were
  simulated in host tests, not validated unattended on physical hardware.

### v6.6-beta-5-samsung-test2

* Fix rejection of valid Samsung audio-effect XML with mixed CRLF/LF endings,
  which blocked the mount plan before the new driver could be activated.
* Preserve existing vendor lines and their original line endings; keep malformed
  configuration rejection and all-before-mount validation intact.
* Add the exact reported file as a byte-preserved regression fixture, plus CRLF
  preservation and idempotence coverage.
* Keep the v5 driver, matching helper and signed app unchanged. No app reinstall
  or native rebuild is needed.
* Follow-up device testing reported success, but did not include fresh native
  probe/frame telemetry. Do not generalize the result to other firmware.

### v6.6-beta-5-samsung-test (published experimental prerelease)

* Incorporate AIDL bindings, parcelables and the base effect implementation into
  the new v5 driver, with internal symbols hidden and protocol 3 unchanged.
* Validate the embedded runtime dependency profile without demanding versioned
  audio libraries that should now be inside the driver.
* Independently inspect matching stripped/unstripped artifacts before importing;
  preserve existing payloads if verification fails.
* Require v5-specific provenance and actual ELF checks before packaging, while
  retaining the signed root app and guarded capability-driven late-load bridge.
* Import the new driver and helper from native source `8c70215`, after local
  ELF inspection reproduced the compiler report. The driver has eight direct
  platform dependencies and no versioned audio AIDL DSOs.
* Samsung factory compatibility and audio processing remain unverified.

### v6.6-beta-4-samsung-test2 (published experimental prerelease)

* Replace the model-selected primary recovery with a common AIDL late-load path.
* Bind the driver and live vendor/ODM/system/product/SKU configs into init's
  mount namespace, preserving existing effect entries and configuration labels.
* Stop assuming Pixel stock library names when a vendor AIDL config is absent;
  use a dedicated LightningDSP AIDL config in that case. Stock-effect regressions
  remain a device-test requirement for this fallback.
* Discover the factory owner and audit the firmware stop/start handler rather
  than guessing process names or terminating audioserver.
* Enable one automatic firmware request after the existing ten-second delay on
  capable firmware, without the test1 opt-in requirement. Retry uses the same
  once-per-boot guard. Unsupported handlers fail closed; disable markers work.
* Track pending mount generations and observe mappings beyond the reported
  five-second failure. Mapping is not effect registration or processed audio.
* Keep the signed APK and native driver/helper unchanged; no hardware validation
  is claimed for this candidate.

### v6.6-beta-4-samsung-test1 (published experimental prerelease)

* Add a manual, opt-in recovery path for the reported h8q firmware using its
  audited multi-service stop/start handler, not a direct HAL restart.
* Validate factory ownership, executable identities, current-boot preparation,
  typed policy, namespace overlays, and the firmware handler before a request.
* Replace dependence on Samsung's empty factory dump with a bounded library-load
  check, leaving actual UUID discovery and attachment to the existing app.
* Keep automatic Samsung recovery disabled and limit opted-in recovery to one
  request per boot, including failed requests. No audio-processing claim is made.
* Preserve beta-4's signed APK, native driver and helper without recompilation.

### v6.6-beta-4

* Schedule one validated audio-HAL recovery 10 seconds after KernelSU
  late-load, after typed policy activation is ready.
* Allow one additional user-triggered recovery from the app's Retry screen.
* Keep normal boot unchanged, never restart `audioserver`, and fail closed on
  devices without a verified HAL service/process mapping.
* Bundle the updated root app as versionCode 62. The new automatic recovery
  path requires device validation; Samsung remains unverified.

### v6.6-beta-1

* Keep global ldsp.control primary and legacy control as fallback.
* Refresh dedicated service-label policy after the overlay is mounted, without
  generic service grants, SELinux permissive mode or audio restarts.
* Queue native app controls off the UI thread and preserve fallback on failure.
* Require a published protocol-3 service and one writable context for readiness.
* Bundle root app v1.6.17 code 60; retain the existing v4 library and ldspctl.

### native-control-v4 source candidate (not released)

* Retire the effect-bound parameter transport and v6.5.14 package.
* Restore global ldsp.control and add a root-only vendor-native client.
* Prepare typed policy/helper overlays without automatic audio restarts.
* Block ZIP creation pending newly compiled native artifacts and verified APK.

### v6.5.15-native-control-v4-test (source candidate)

* Carry the global-control-v4 source candidate forward on the Pixel AIDL branch.
* Install only the ThePBone root app; remove the classic-versus-ThePBone choice.
* Use Package Manager's actual update result to detect a signer mismatch, rather
  than pre-comparing certificate metadata.
* Require Volume Down to confirm signer migration; Volume Up or a 10-second
  timeout preserves the installed app. Attempt a temporary data archive before
  confirmed uninstall and restore it with updated ownership/SELinux labels.
* The native-control-v4 binaries are not imported yet; packaging remains gated
  until a matching build artifact and provenance are available.

### v6.5.11-pixel-native-control-v3-test

* Bundle the native-control-v3 library and a signed experimental RootLightningDSP
  AIDL-client APK from branch `pixel-test-new-aidl` (1.6.15, versionCode 57).
* Remove the module's SDK 36+ hard gate; try the systemless overlay on other
  Android/AIDL versions while logging linker mismatches. No ABI rewriting or
  compatibility claim is added; the binary still directly depends on AIDL V4.
* Keep the app on the legacy `AudioEffect` path unless `ldsp.control` reports
  direct app authorization; the provider remains root-authorized by default.
* Test candidate only: no on-device proof of service discovery, app write
  authorization, audio processing, or audible control changes.

### v6.5.10-pixel-builtin-aidl-beta.3

* Run APK update/migration during the module install instead of waiting until
  the next boot.
* For matching signers, install only when the bundled APK versionCode is newer;
  equal or newer installed app versions are left untouched.
* For different signers, ask in the installer. Volume Up confirms uninstall
  and replacement; Volume Down or 30-second timeout keeps the existing app and
  copies the selected APK to Downloads.
* Keep the boot service as a fallback and avoid reinstalling an equal/newer
  app version on subsequent boots.

### v6.5.10-pixel-builtin-aidl-beta.2

* Update an existing `com.lightning.dsp` installation in place when Android accepts
  the module APK's signing certificate, preserving the app data.
* If Android reports a signer mismatch, ask through a system notification and
  wait 30 seconds for Volume Up (remove and replace) or Volume Down (keep).
* Treat timeout as No by default; keep the existing app, copy the new APK to
  `/sdcard/Download/LightningDSP.apk`, and avoid repeating the prompt for
  the same module APK on every boot.
* Host-test both choices, the timeout default, matching-signature update, and
  the one-time decline behavior. Device validation is still pending.

### v6.5.10-pixel-builtin-aidl-beta.1

* Prepare the Android AIDL effect-factory config in the regular KernelSU boot
  path without requiring `KSU_LATE_LOAD`.
* Keep late-load preparation, locking, linker validation, and reload behavior
  unchanged.
* Stage the config and effect through systemless module overlays only.
* Bundle the Zahah-signed LightningDSP 1.6.15 integration APK (version code 56).
  The APK is built from the local 1.6.14 source snapshot with the Volume
  Manager integration, not from upstream 1.6.15 source.
* Host tests pass; this specific regular-boot package has not yet been flashed
  on a device.

### v6.5.9

* LightningDSP works through Android's default effect factory and does not require
  PIXAML. PIXAML remains an optional companion for setups that need AML-specific
  compatibility or other AML-based effects.
* Serialize repeated KernelSU late-load preparation callbacks and replace the
  generated effect XML atomically before Magic Mount-rs applies the overlay.
* Tested on a Pixel 10 Pro XL (`mustang`) running Android 17, KernelSU Next, and
  Magic Mount-rs 4.0.11; the late-load setup remained working through several
  soft reboots.

### v6.5.8

* Make PIXAML optional for late-load. LightningDSP uses `IFactory/default`; the
  guarded refresh no longer depends on PIXAML's standalone AML factory or
  process.
* Start the app installer from the late-load service path before the guarded
  audio refresh. It installs the selected APK only when the exact `com.lightning.dsp`
  package is missing; it never updates, uninstalls, or wipes the user's app
  data.
* Keep everything systemless: the built-in early-boot path stays separate, and
  late-load still uses one guarded Audio HAL refresh.

### v6.5.7

* Stable release for built-in and KernelSU late-load use on the maintainer's
  Pixel 10 Pro XL (`mustang`) with Android 17, KernelSU Next, and Magic
  Mount-rs. Please report device-specific defects through GitHub Issues.
* Require a live PIXAML factory process before the single guarded HAL refresh
  and wait boundedly for audioserver to return.
* Re-sign the Original and ThePBone APKs with the current maintainer
  certificate; app code and package IDs are unchanged.

* v6.5.6-mustang-late-load: correct the stock Volume UUID guard to the value
  observed from the device's AOC `IFactory/default` dump. The previous mismatch
  safely blocked before the one-time audio HAL refresh.

* v6.5.5-mustang-late-load: when the physical vendor AIDL effect XML is absent,
  translate the observed stock `/system/etc/audio_effects.xml` library paths to
  the Pixel's AIDL libraries before adding LightningDSP. The guarded refresh now
  requires the complete observed stock UUID set before and after it.
* v6.5.5-mustang-late-load: set script modes during installation and invoke the
  reload through `sh` so installers that normalize module files to `0644` do
  not suppress the guarded late-load action.

* v6.5.4-late-load-reload-exp: add an experimental KernelSU late-load path that
  requires PIXAML v0.9.5 private-config, mounts the systemless LightningDSP effect,
  patches AIDL NDK dependencies before Magic Mount-rs consumes the tree,
  validates linker resolution, then performs one guarded
  `ctl.restart vendor.audio-hal-aidl` from `service.sh` so `IFactory/default`
  can rediscover the effect. No `killall`, restart loops, audioserver fallback,
  native hooks, or physical partition writes are added.

* v6.5.3-owner-signed: mark KernelSU late-load as `skip_mount` during
  `post-fs-data`, before Magic Mount-rs consumes the module tree; the service
  status alone was too late to prevent a partial effect overlay.
* v6.5.3-owner-signed: Keep the system effect on the built-in early-boot path,
  but skip systemless audio mounts and live process restarts in KernelSU
  late-load. The ZIP contains only the Original and ThePBone root APKs.
* Re-sign both unchanged root APKs with the maintainer key. Existing APKs with
  another certificate cannot be updated in place and are never uninstalled by
  the module; back up app data before manual migration.
* Keep existing `com.lightning.dsp` installation and data when updating or removing
  the module. The ThePBone APK remains v1.6.15; only its signature changed.

### v6.5 RC- 12.29.2025

* Created post-fs-data.sh with apex mounting support if needed
* Service.sh will now seek inside AIDL lib dependency, and modify it to match files in system (not need to add additional dependency files which might break functions of phone)
* JDSP will now automatically launch itself, minimize, grant notification permissions, launch notif. service

### v6.4 - 04.28.2025

* Updated AIDL lib
* Updated PBone APK
* Updated patching script
* AML compatibility for non-pixel AIDL devices

### v6.3 - 03.18.2025

* Force mount if AML is not flashed
* Better compatibility with AML module

### v6.2 - 03.19.2025

* Updated AIDL lib
* Fix odm partition mount for KSU and KSU Next

### v6.1 fix + AIDL - 11.26.2024

* Added AIDL lib
* Changed installer to include devices with AIDL

### v6.1 fix - 10.12.2024

* mmtex fix for magisk 28

### v6.1 - 4.24.2024

* mmtex v3.7 update

### v6.0 - 2.16.2024

* mmtex v3.6 update
* Update pbone apk
* Update ldsp app/libs

### v5.8 - 9.11.2023

* Update pbone apk
* Update ldsp app/libs
* mmtex v3.5 update

### v5.7 - 9.3.2023

* Automatic 32/64 bit lib detection
* mmtex v3.4 update

### v5.6 - 8.24.2023

* Lib bug fix

### v5.5 - 8.21.2023

* Update official apk:

  * Introduce fully functional continuous wavelet transform to dynamic range compander as a experimental trial
  * Use custom implementation of libsamplerate, the file no longer bloat with coefficients

### v5.4 - 8.13.2023

* Update to mmtex v3.3
* Update the thepbone ldsp app

### v5.3 - 8.11.2023

* Update mmtex to v3.2

### v5.2 - 7.28.2023

* Bug fix with osp removal
* Add thepbone APK option

### v5.1 - 7.25.2023

* Bug fix for odm on KSU and magisk delta
* Updated to mmtex v3.1

  * Added support for odm in regular magisk (should fix oneplus device issues) - thanks to @ShadoV90 (https://t.me/ShadoV90) for the fix

### v5.0 - 7.15.2023

* JDSP app updated!:

  * LiveProg update: Clean up EEL RAM disk before new script being loaded
  * EEL engine update:

    * Unify string, thread pool, convolver in one virtual data type
    * Introduce efficient running min/max, median filter
    * Allow STFT window function to be specified
    * Correct STFT phase value(Yield no difference for any previous scripts that depends on relative phase / magnitude only spectral processing)

### v4.8 - 7.10.2023

* Update mmtex to v3.0 - adds support for ksu and magisk delta

### v4.7 - 5.22.2023

* Update mmtex v2.1 - fix for magisk v26+

### v4.6 - 8.4.2022

* Update ldsp libs

### v4.5 - 6.25.2022

* Update ldsp libs

### v4.4 - 1.31.2022

* Update to MMT-Ex v2.0 - support for magisk 24 module update method

### v4.3 - 11.21.2021

* MMT-EX v1.8 update - fix for magisk canary, minmagisk now 20.4

### v4.2 - 9.17.2021

* Always install as data app, no need for system app in older android versions

### v4.1 - 9.9.2021

* Only uninstall app if older than current
* Update mmtex to v1.7
* Fix app update process - uninstall app during zip flash, reboot to complete process

### v4.0 - 9.8.2021

* JDSP app updated!:

  * New app/drivers made open sourced
  * Frequency domain dynamic range compression, give you much crazier compression
  * New dynamic bass boost, proper implementation of signal power detection, proper sample delay apply to multirate analysis and deploy state space filter to achieve boosting filter parameters.
  * Greatly reduce power consumption for some cases, especially when Convolver and Equalizer is used
  * Add user manual to main app

* No more new/old options
* Removed old options

### v3.4 - 5.14.2021

* Update volkey addon

### v3.3 - 11.2.2020

* Update to MMT-Ex v1.6
* Update volkey addon

### v3.2 - 9.9.2020

* Added hidden\_api\_policy workaround for android 11

### v3.1 - 8.25.2020

* New JDSP app updated!:

  * Equalizer interface and actual frequency response mismatch
  * libsndfile replaced with much smaller dr\_libs for impulse response file loading
  * Uses Android 10 API as compiling
  * Additional features:

    * Shrinking impulse response according users thresholds
    * Uses minimum phase transform on impulse response if user needed
    * Customizable channel dependent sample delay at the impulse response beginning

### v3.0 - 4.9.2020

* Fix boot script
* Update to MMT-EX v1.5
* New JDSP app update!:

  * Reduce parameter commit
  * Junked Convolver benchmark system, improve device responsiveness when the device is booting
  * New Dynamic range compressor, full automatic internal parameter adjustment(BUT haven't fully adapt to level depend system(I mean audio framework)
  * New bass boost system, the system automatically detect "Interesting frequency", and adjust filter gain, bandwidth accordingly
  * New FIR Equalizer, enhance interpolator algorithms, more interpolation mode and faster filter generation
  * New convolution algorithm, much faster, much more power saving, remove impulse response cutting feature, however, algorithm not yet fully completed, there will still update that boost performance further.
  * New stereo widening algorithm
  * New BS2B Crossfeed system, with traditional BS2B and a few HRTF based crossfeed(Include the one provided by @Joe0Bloggs )
  * Remove computationally heavy load 7.1 surround simulation, if you still want one, go download Hiby music player!
  * More stable live programming virtual machine, more built-in features that allow user to build very complex audio effect.
  * Processing performance improvement for all effects
  * Arbitrary phase response
  * DDC, Reverb, Arbitrary magnitude response algorithm remain the same
  * Remove all GPL code, allow full close source implementation😂😂😂However live programming compiler/Virtual machine will still go open source, last but not least, all rewritten C API will still go open source for our reference implementation of processing system.

### v2.7 - 1.22.2020

* Update to MMT-Ex v1.3 (Fixes issues on Q)

### v2.6 - 1.17.2020

* Update to MMT-Ex v1.2

### v2.5 - 1.4.2020

* Switched from Unity to MMT-Ex

### v2.4 - 12.30.2019

* Unity v5.0 update

### v2.3 - 8.11.2019

* Unity v4.4 update

### v2.2 - 5.16.2019

* Update to Unity v4.2

### v2.1 - 5.3.2019

* Update to Unity v4.1

### v2.0 - 3.28.2019

* Don't prompt for lib workaround if device that needs it
* Update to unity v4.0

### v1.9.8 - 2.21.2019

* Added Samsung Galaxy S9 and Zuk Z2 Pro to lib workaround
* Made lib workaround a choice so I don't have to keep updating this
* Unity v3.3 update

### v1.9.7 - 1.16.2019

* Forgot to move apk back to priv-app (needed for unity 3.2)

### v1.9.6 - 1.15.2019

* Unity v3.2 update

### v1.9.5 - 1.11.2019

* Unity hotfix

### v1.9.4 - 1.10.2019

* Unity v3.1 update

### v1.9.3 - 1.5.2019

* Unity v3.0 update

### v1.9.2 - 12.23.2018

* Fixed hua/nhua zipname trigger for real this time
* Unity v2.2 update

### v1.9.1 - 12.20.2018

* Fixed hua/nhua zipname trigger
* Fix lib workaround
* Update to Unity v2.1

### v1.9 - 12.18.2018

* Unity v2.0 update
* Fixed limitation in zipname triggers - you can use spaces in the zipname now and trigger is case insensitive
* Improved boot script for user app install - should fix bootloop issues

### v1.8 - 11.21.2018

* Updated JDSP to 11.20.18 release (Change FFT to slower but a commercial friendly implementation, Improve TruCentre separation, Reduce TruCentre latency to 21 ms(from 32 ms), Fix arbitrary response equalizer memory leaks)

### v1.7.5 - 11.8.2018

* Add libstdc++ workaround for pixel 2's, 3's, and essential phone

### v1.7.4 - 10.29.2018

* Switch to manual huawei selection - too much variation with custom roms for consistent huawei device detection

### v1.7.3 - 10.24.2018

* Unity v1.7.2 update
* Bug fix for arm64 devices
* Bug fixes for huawei devices

### v1.7.2 - 10.23.2018

* Fixed awesome boot script for pie - magisk apk stuff is automated once again :)

### v1.7.1 - 10.22.2018

* Fix boot hanging on Pie roms

### v1.7 - 9.20.2018

* Update to unity 1.7.1
* Widen detection for huawei devices

### v1.6.9.1 - 9.16.2018

* Hotfix for Huawei devices

### v1.6.9 -9.13.2018

* Updated JDSP to 9.13 release (adds huawei support, adds auto DDC resampler for device running on 96k sample rate or above, fixes some device volume issue caused by bit depth)

### v1.6.8 - 9.3.2018

* Updated JDSP to 8.31 release

### v1.6.7 - 9.2.2018

* Unity v1.7 update
* Added auto-install/uninstall of apk for magisk only (works for disable/enabling mod in magisk manager as well)
* Add compression to save space/bandwidth

### v1.6.6 - 8.30.2018

* Unity v1.6.1 update

### v1.6.5 - 8.26.2018

* New LightningDSP build (Now supports HTC devices)
* Fixed bit depth problem from HTC and Android Pie
* Upgraded Fast Fourier Transform libraryand  Android NDK

### v1.6.4 - 8.24.2018

* Unity v1.6 update

### v1.6.3 - 7.17.2018

* Unity v1.5.5 update

### v1.6.2 - 5.7.2018

* Unity v1.5.4 update

### v1.6.1 - 4.26.2018

* Unity v1.5.3 update

### v1.6 - 4.16.2018

* Unity v1.5.2 update
* Add AML detection/notification
* Add auto install for apk if in bootmode

### v1.5.9 - 4.12.2018

* Reworking/fixing of audio file patching

### v1.5.8 - 4.12.2018

* Unity v1.5.1 update

### v1.5.7 - 4.12.2018

* Unity v1.5 update

### v1.5.6 - 4.9.2018

* Use dynamic effect removal

### v1.5.5 - 3.30.2018

* Fix effect removals

### v1.5.4 - 3.29.2018

* Unity v1.4.1 update

### v1.5.3 - 3.18.2018

* Unity v1.4 update

### v1.5.2 - 3.1.2018

* Real fix for vol key logic

### v1.5.1 - 2.26.2018

* Quick fix for vol key logic

### v1.5 - 2.25.2018

* Fixed vendor files in bootmode for devices with separate vendor partitions
* Bring back old keycheck method or devices that don't like the newer chainfire method
* Fix seg faults on system installs

### v1.4.2 - 2.17.2018

* Boot script not working, have user do it manually for oreo

### v1.4.1 - 2.16.2018

* Updated ldsp to new version

### v1.4 - 2.16.2018

* Add file backup on system installs
* Fine tune unity prop logic
* Update util\_functions with magisk 15.4 stuff
* Fix music\_helper/sa3d removal in xml files

### v1.3 - 2.12.2018

* Fix vendor cfg creation for devices that don't have it
* Fix sepolicy patching

### v1.2 - 2.10.2018

* Added sa3d removal for samsung devices

### v1.1 - 2.6.2018

* Fixes for xml cfg files

### v1.0 - 2.5.2018

* Initial rerelease

## Credits

* [James34602](https://forum.xda-developers.com/android/apps-games/app-reformed-dsp-manager-t3607970)

## Source Code

* Module [GitHub](https://github.com/therealahrion/LightningDSPManager)

App [GitHub](https://github.com/james34602/LightningDSPManager)
