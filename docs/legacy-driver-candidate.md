# Legacy HIDL driver test package

The normal ARM64 dual-entry payload is unchanged. A diagnostic package can add
two separately built AELI-only libraries from the same source commit:

- `common/files/legacy-armv7/lightningdsplib.so`
- `common/files/legacy-arm64/lightningdsplib.so`

After importing the actual binaries, record their inspected provenance:

```sh
python3 tools/prepare_legacy_candidate.py \
  --source-commit <native-source-commit> \
  --readelf <trusted-llvm-readelf>
```

The optional `native-control/legacy-candidate.json` enables inclusion of both
libraries and the read-only installer selector. Missing, modified, wrong-ABI or
unexpected export/dependency payloads stop packaging. No library is generated
or relabelled by this step.

ARMv7 selection requires one registered HIDL effects server, matching ELF32
ARM executable and mapped 32-bit effects loader. ARM64 legacy selection also
requires Android API 34 and the explicit empty marker
`native-control/legacy-arm64-opt-in` in the diagnostic package. This marker
does not change the normal package.

An AIDL factory observed by the installer or an unverified/ambiguous HIDL
server keeps the dual-entry path. Selection does not authorize HAL restart,
change SELinux, or prove that a factory advertises or processes the effect.
Legacy-only installs skip the AIDL control/dependency and late-load recovery
paths. They require a normal module boot. The ARMv7 case retains the existing
ARM64 driver in the separate lib64 tree, never in the 32-bit tree.

The legacy-only driver does not publish `ldsp.control`. The app must use its
existing AudioEffect fallback for controls. Confirm discovery of the expected
UUID, attachment and audible processing on each test firmware before describing
these profiles as supported.

The beta.9 test package uses the official Soong build from native source
`f33dab4c79a02eba340c623b091ee777082d3194`. Both stripped libraries are
archived under `LegacyAELI/f33dab4/` in the private LibLightningDSP-Builds
repository at commit `3c18198a011eabdf6724b5b0c3b024621a0cb867`.
