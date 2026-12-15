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
