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
