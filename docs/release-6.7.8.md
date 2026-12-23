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
