# LightningDSP 6.7.3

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
