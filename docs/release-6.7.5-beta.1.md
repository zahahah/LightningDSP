# LightningDSP 6.7.5-beta.1

This pre-release includes LightningDSP Manager **1.7.5-beta-1**. The module ZIP contains the same signed root APK published in the app repository.

### Temporary-root hooks and Volume Manager
- Carry the app's temporary-root hook recovery updates: inactive System Framework and SystemUI hooks can be reloaded with a supported root-manager soft reboot, with one automatic recovery attempt per boot when enabled.
- Keep the root-powered Volume Manager available while the optional SystemUI hook is inactive, including after SystemUI restarts.
- Keep the stable KernelSU update feed on **6.7.4/code 227**. This pre-release does not move the stable update channel.

### Package details
- Module **6.7.5-beta.1 (228)** · Root app **1.7.5-beta-1 (170)**.
- The ARM64 audio driver, `ldspctl`, effect UUIDs and native-control protocol are unchanged from 6.7.4.
- Android 14/API 34 remains the minimum supported version, with Android 17 as the development focus. Global and Session Mode on KernelSU need a compatible mounting metamodule; Fusion needs root only.
- The optional SystemUI panel needs a compatible Vector/LSPosed framework and SystemUI scope. Legacy drivers are selected only for verified HIDL audio hosts.
- Device firmware determines which audio paths and hooks are available.

This is a test pre-release and does not replace stable 6.7.4 or advance the stable update feed.
