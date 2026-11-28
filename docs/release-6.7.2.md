# LightningDSP 6.7.2-beta.7

This pre-release carries forward the work-profile, Fusion exclusion, SystemUI and late-load work from beta.2, and adds the Android 14/15 native compatibility rebuild, Android-specific app defaults, the Extra Post Gain fix and Reverb intensity control in the DSP library. It does not update the stable KernelSU feed.

### Changes

#### Module and app package
- Package the owner-signed root universal app **1.7.2/code 158** in module **6.7.2-beta.7/code 219**. The app source is pinned to the committed `zahahah/LightningDSP-App` revision recorded in `native-control/ldsp-candidate.json`.
- Fix an app crash when binding the Reverb intensity slider: a literal `%` unit was being interpreted as an incomplete Java format conversion. The value is now formatted separately from its unit, with regression tests for percent and dB labels.
- Keep the stable feed at **6.7.1/code 212**. This Actions candidate does not change the stable update channel.

#### Work profiles and app controls
- Show work-profile apps distinctly in Volume Manager with separate per-app volume and DSP controls. Enable work-profile processing by default only when Android exposes an eligible profile; preserve saved choices.
- Keep full Android UIDs and personal/work separation in Session and Fusion. Fusion routing still depends on Android exposing the app inventory through the supported root path.

#### Fusion exclusions
- On ARM64 Android 17/API 37, use a guarded AudioPolicyService AIDL rule update for large Fusion exclusion lists while keeping the relay and owned remote-submix route.
- The transport guard supports up to 8,192 UID entries; it is a defensive bound, not literally unlimited. Other Android versions retain the existing AudioPolicy rule path.
- This path has been exercised on the project's Pixel 10 Pro XL, not across all Android 17 OEM builds.

#### SystemUI volume panel and late-load recovery
- Carry forward the opt-in SystemUI replacement improvements for initialization, stock fallback until the LDSP surface is ready, centered/content-sized expansion, lock-screen transitions, and touch pass-through outside the visible panel. It still requires a compatible Vector/LSPosed hook; the stock panel remains the fallback.
- Carry forward the narrowly scoped KernelSU recovery for the verified Samsung Exynos AIDL effects factory, including live factory, namespace and configuration checks and a verified firmware reload handler. It does not restart `audioserver` directly or relax SELinux.
- Stop the unused Notification Listener component from being rebound in Global or Fusion when Volume Manager media controls are off. Keep it available for Session Mode and when media controls are enabled; this changes component availability, not the stored notification-listener permission.
- The module package embeds the legacy-hook root APK. The app repository also provides a separate libxposed API 102 test candidate; these builds are alternatives with the same package and signing certificate.

#### Android 14 and 15 native compatibility
- Rebuild the ARM64 audio driver and `ldspctl` helper with an Android 14/API 34 minimum. Compile the generated control interface and the statically embedded effect AIDL backend at the same API floor. The same driver build includes the new Reverb intensity DSP parameter.
- Check both final ELF files for Binder NDK imports newer than API 34, the known API 36 transaction-name import, runtime dependency leaks, and the expected driver factory exports.
- Preserve the AudioEffect UUIDs, AIDL and legacy AELI entry points, `ldsp.control`, and protocol 3.
- Build and ELF checks do not prove effect discovery or audible processing on an Android 14 or 15 device. Live-device validation remains pending.

#### Processing mode defaults
- Fresh root installs on Android 14/API 34 and Android 15/API 35 default to **Global Mode**. Existing saved processing choices remain unchanged.
- **Fusion Mode** remains selectable. Its description now notes the per-app effect control and potential stability benefit, while warning that it can add audio delay.

#### Fusion latency investigation
- The module's HAL driver is not the Fusion relay's audio path. Fusion captures and plays through the app's supervised relay, so this native compatibility rebuild does not change Fusion latency or its DSP algorithm.
- No native DSP algorithm or output buffer was changed without measured evidence that it was the bottleneck.

#### Extra Post Gain
- Keep the normal range at +/-15 dB. When the opt-in expansion is enabled, the app DSP setter and effect-parameter path now accept up to +/-30 dB.
- Disabling the expansion clamps the saved value back to +/-15 dB; non-finite inputs are replaced with unity gain. No gain is raised automatically.

#### Reverb / Virtual Room intensity
- Add a 0–100% Reverb intensity control backed by the DSP library and expose it in the effect controls and Volume Manager intensity gesture.
- 100% preserves the existing preset output; 0% is dry. Intermediate changes ramp smoothly in the audio callback, and intensity changes do not reapply the preset or clear its reverb tail.

### Requirements and limitations

This is a root-only module with an ARM64 driver; APK support for multiple ABIs does not make the driver universal. On KernelSU, a mounting metamodule such as Magic Mount or NoMount is required. Global Mode still cannot remove one app from a shared output mix. Work-profile routing depends on the Android package inventory, and SystemUI replacement depends on the selected app scope and a compatible Vector/LSPosed runtime.

Static ELF and host-test results do not replace Android 14/15 device validation. The intensity control has host regression coverage but still needs listening tests on devices. Device firmware, effect-host implementation, root mounting and audio route still affect runtime behavior.

### Corrections in progress before stable

- We are investigating intermittent Fusion distortion reported with SBC Bluetooth audio. LDAC has been stable in reports so far; the cause is not confirmed and no fix is claimed here.
- We are continuing work on the hooked SystemUI volume panel for Samsung One UI, where it can remain unreliable. It has been stable in testing on the project's Pixel 10 Pro XL, but that does not establish Samsung or device-wide compatibility.
- We are investigating late-mounted audio APEX availability in temp-root environments. The guarded Exynos late-load path does not yet establish that this separate timing case is fixed.

This pre-release is for testing. It does not replace stable 6.7.1 or advance the KernelSU stable update feed.
