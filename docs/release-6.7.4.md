# LightningDSP 6.7.4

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
