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
- The optional SystemUI panel and Disable App Audio Focus need a compatible Vector/LSPosed framework and their respective scopes. Legacy drivers are available for verified HIDL audio hosts, including 32-bit hosts on 64-bit Android. Device firmware determines which audio paths and hooks are available.
