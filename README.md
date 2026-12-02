# LightningDSP

**Your music, with a little more say in how it sounds.**

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/images/1.jpg" width="280" alt="LightningDSP audio effects" /></td>
    <td width="33%" align="center"><img src="docs/images/2.jpg" width="280" alt="Audio Processing modes and settings" /></td>
    <td width="33%" align="center"><img src="docs/images/3.jpg" width="280" alt="Per-app Volume Manager" /></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/images/4.png" width="280" alt="Compact floating volume panel" /></td>
    <td width="33%" align="center"><img src="docs/images/5.png" width="280" alt="Floating effects and media controls" /></td>
    <td width="33%" align="center"><img src="docs/images/6.png" width="280" alt="Expanded floating system volume panel" /></td>
  </tr>
</table>

The project is focused on Android 17, with Android 14/API 34 as its minimum supported version.

LightningDSP is my audio pocket knife for Android: a root audio-effects module and companion app for shaping sound and managing volume. Keep your favorite music player. LightningDSP works alongside it.

The latest stable releases are **LightningDSP module 6.7.1** and **LightningDSP app 1.7.1**. The module includes the signed root app. The APK alone does not install the audio driver.

The current pre-release is [module 6.7.2-beta.9](https://github.com/zahahah/LightningDSP/releases/tag/v6.7.2-beta.9) with [app 1.7.2-beta-9](https://github.com/zahahah/LightningDSP-App/releases/tag/LightningDSPManager-1.7.2-beta-9). Test builds are also available from [module Actions](https://github.com/zahahah/LightningDSP/actions/workflows/main-module-artifacts.yml) and [app Actions](https://github.com/zahahah/LightningDSP-App/actions/workflows/root-artifacts.yml).

## Shape your sound

LightningDSP includes tools for more than bass and treble:

- **FIR and IIR equalizers** for shaping the frequency response.
- **Convolver and DDC/VDC** for impulse responses and compatible headphone profiles.
- **Compander, limiter and Extra Post Gain** for dynamics and output level.
- **Crossfeed, stereo width, bass boost, reverb and tube-style effects** for different listening preferences.
- **Live Programmable DSP** for custom EEL scripts.
- **Presets, profiles and backups** for saving and moving your settings.

Start with small changes, listen at a comfortable volume and keep what works for you.

## Choose how audio is processed

Global Mode, Session Mode and Fusion Mode are in **Audio Processing**. They are mutually exclusive.

- **Global Mode** applies effects to Android's default audio mixer. It does not support per-app effect control.
- **Session Mode** applies effects per app and lets you control effects for each app. A few glitches may occur, and it may use more battery. Media session scanning can help find apps that do not announce their audio sessions.
- **Fusion Mode** routes app audio through a virtual relay and applies effects. It lets you control effects per app. It is the most stable mode, but may add some delay. Apps excluded in Volume Manager use Android's normal audio route. Fusion needs root, not Vector/LSPosed.

New root installs start in **Session Mode** on all supported Android versions. Volume Manager, app DSP buttons and compatible media controls are enabled by default. Updates keep saved choices. **Include system sounds** is off by default in Session and Fusion; turn it on to process eligible keyboard, notification and other system sounds.

**Cover additional sessions** can add eligible sessions not already covered by the selected path. **Improve app compatibility** and **Reuse AAudio session** are optional hooks for selected apps in Vector/LSPosed. They are not needed for normal Fusion processing.

The app also supports separate work-profile audio processing and shows work apps with a briefcase badge in Volume Manager when a work profile is available.

## LightningDSP Volume Manager

Volume Manager is part of the root app. It manages per-app volume, mute, balance, DSP power, pins, visibility and order. Active, recent and inactive apps are available, including apps that are not currently playing. It also includes system streams, themes, a floating panel, media controls and backup/restore.

Use the **Edit** control to change and save the order of apps or streams. In the DSP card, long-press and drag an effect button to change the effect order. In the floating panel, tap the LightningDSP icon to show or hide its DSP controls. Use **Power** to turn DSP processing on or off, and tap an individual effect button to toggle that effect.

Long-press an effect button with an intensity control to select it for the slider. Adjust its value in the panel. Effects without a quick intensity control open their settings. The panel can show compatible media play/pause controls and per-app DSP buttons in Session and Fusion modes.

The optional **Use SystemUI hook to replace the stock volume panel** setting shows the LDSP panel through the SystemUI volume path. It requires LightningDSP to be enabled for SystemUI in a compatible Vector/LSPosed setup. The regular root Volume Manager works without that hook; the stock panel remains the fallback when the replacement is not ready.

When Volume Manager is enabled, panel replacement turns on by default after the live SystemUI hook is ready, if the user has not saved a choice. Existing choices, including turning it off, are preserved.

## Android support and installation

**Android 14/API 34 is the minimum supported version**, and Android 15/API 35 is supported too. Development and builds are currently focused on **Android 17**; the native binaries target Android 14 or later. The main audio-effect driver is ARM64. The universal APK supports more app ABIs, but that does not make the module driver universal. Separate legacy drivers are selected only for compatible audio hosts.

1. Download a module ZIP and install it with a compatible root manager.
2. Complete the activation or reboot procedure required by that manager.
3. Open LightningDSP and grant **the app itself** root access. Root granted to ADB or another app does not grant the app access.
4. Choose a processing mode, play audio and try a small EQ change.

On KernelSU, install a mounting metamodule such as **Magic Mount** or **NoMount**. Magisk does not require a KernelSU metamodule. Device firmware, audio-effect host, root mounts and audio route can still affect compatibility.

## Presets and diagnostics

The installer places public example presets in `/sdcard/LightningDSP/Presets`. The app's own library is separate, normally at `Android/data/com.lightning.dsp/files/Presets`. Use the app's import/export controls to move presets between them.

**Enable diagnostic mode** is off by default. It adds local logs to help troubleshoot the app and module; it does not record audio or upload logs. Logs can include app and device information, so treat them as private.

For the native control interface and module contract, see [LIGHTNINGDSP-CONTROL.md](LIGHTNINGDSP-CONTROL.md). The [changelog](changelog.md) records release changes.

## Keeping up to date

The app checks for **stable module releases** only. It does not offer pre-releases or app-only releases. **Download** opens the release page; **Skip** ignores only that release. Automatic checks can be disabled in Settings. KernelSU Manager uses the same stable update channel.

## Coming from JamesDSP?

LightningDSP continues my JamesDSP-based work under a new name. The previous stable releases remain available as [JamesDSPManager-Classic 6.6](https://github.com/zahahah/JamesDSPManager-Classic/releases/tag/v6.6) and [RootJamesDSP-Classic 1.6.17](https://github.com/zahahah/RootJamesDSP-Classic/releases/tag/v1.6.17).

During an **explicit module flash**, the installer verifies the old `ainur_jamesdsp` identity, marks that module disabled, and removes its directory before installing LightningDSP. It also removes the old `james.dsp` app and installs `com.lightning.dsp`. These are different Android packages, so private app data is not migrated. Export presets you want to keep first. Updating `com.lightning.dsp` with the same certificate preserves its data; a signature mismatch uses the existing confirmation and best-effort backup flow. Boot does not silently uninstall apps, and removing the module does not remove the LightningDSP app.

## Credits and licensing

LightningDSP is based on JamesDSP. Renaming my maintained project does not replace the people who built its foundations or their licenses. Thank you to [James Fung (james34602)](https://github.com/james34602/JamesDSPManager), [ThePBone](https://github.com/ThePBone/RootlessJamesDSP), the [original JamesDSPManager module](https://github.com/therealahrion/JamesDSPManager), [ShadoV90](https://github.com/ShadoV90/JamesDSPManager), zackptg5, ahrion and anonymix007, alongside the contributors credited in those projects.

The native library's GPL-2.0 license is included in [native-control/LightningDSP-Main-LICENSE.txt](native-control/LightningDSP-Main-LICENSE.txt). Other notices and attribution remain in the source and companion repositories. The [Classic repositories](https://github.com/zahahah/JamesDSPManager-Classic) preserve the pre-rebrand releases and history.
