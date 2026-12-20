# LightningDSP 6.7.8-fusion-idle-test-1

Test build for issue #5. With **Auto-suspend Fusion when idle** enabled, Fusion releases its capture route after 30 seconds without routed audio while the screen is off. It starts again when the screen wakes. Audio that starts while suspended uses Android's normal route until Fusion resumes.

This is not a stable release. The audio driver is unchanged.

- Module **6.7.8-fusion-idle-test-1 (232)** · Root app **1.7.8-fusion-idle-test-1 (174)**.
- Android 14/API 34 is the minimum. Global and Session Mode on KernelSU require a compatible mounting metamodule; Fusion needs root only.
- The panel hook needs a compatible Vector/LSPosed framework. Legacy drivers are for verified HIDL audio hosts. Device firmware determines which audio paths and hooks are available.
