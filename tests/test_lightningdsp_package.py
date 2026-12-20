from pathlib import Path
from hashlib import sha256
import json
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]

import sys
sys.path.insert(0, str(ROOT / 'tools'))
import package_lightningdsp as package


class LightningDSPPackageTests(unittest.TestCase):
    def test_android_14_floor_rejects_api_36_binder_import(self):
        self.assertEqual(34, package.elf_gate.verify_android_api_imports(
            '1: 0000 0 FUNC GLOBAL DEFAULT UND AServiceManager_registerForServiceNotifications@LIBBINDER_NDK34 (2)',
            34))
        with self.assertRaisesRegex(ValueError, 'LIBBINDER_NDK36'):
            package.elf_gate.verify_android_api_imports(
                '1: 0000 0 FUNC GLOBAL DEFAULT UND AIBinder_new@LIBBINDER_NDK36 (2)', 34)
        with self.assertRaisesRegex(ValueError, 'transaction-name import'):
            package.elf_gate.verify_android_api_imports(
                '1: 0000 0 FUNC GLOBAL DEFAULT UND AIBinder_Class_setTransactionCodeToFunctionNameMap@LIBBINDER_NDK36 (2)',
                34)

    def test_rebrand_zip_is_deterministic_and_contains_only_the_current_identity(self):
        with tempfile.TemporaryDirectory() as tmp:
            outputs = [Path(tmp) / 'one.zip', Path(tmp) / 'two.zip']
            with patch.object(package, 'verify_candidate', return_value={
                    'appSource': {'branch': 'fix/issue-5-fusion-idle-suspend', 'commit': package.APP_SOURCE_COMMIT}}), \
                    patch.object(package.subprocess, 'check_output', return_value='test/issue-5-fusion-idle'):
                hashes = [package.build(output, ROOT) for output in outputs]

            self.assertEqual(outputs[0].read_bytes(), outputs[1].read_bytes())
            self.assertEqual(hashes[0], hashes[1])
            with ZipFile(outputs[0]) as archive:
                names = set(archive.namelist())
                self.assertIn(package.DRIVER, names)
                self.assertIn(package.HELPER, names)
                self.assertIn(package.APP, names)
                self.assertIn('common/files/LightningDSP.apk.meta', names)
                self.assertIn('module.prop', names)
                self.assertIn(b'updateJson=https://raw.githubusercontent.com/zahahah/LightningDSP/master/update.json\n',
                              archive.read('module.prop'))
                self.assertNotIn('update.json', names)  # KernelSU fetches this using updateJson.
                self.assertIn(f'docs/release-{package.VERSION.removeprefix("v")}.md', names)
                self.assertIn('LIGHTNINGDSP-CONTROL.md', names)
                for private_test_note in (
                        'docs/all-mixers-test.md', 'docs/samsung-volume-panel-test.md',
                        'docs/keep-effects-ready-test-37.md', 'docs/focused-session-test-38.md',
                        'docs/focused-session-test-39.md', 'docs/focused-session-test-40.md',
                        'docs/focused-session-test-42.md', 'docs/fusion-mode-beta-5.md',
                        'docs/diagnostic-mode-beta-6.md', 'TEMP-ROOT-RELOAD.md',
                        'SAMSUNG-RECOVERY.md', 'NATIVE-CONTROL.md', 'PIXEL_TEST.md'):
                    self.assertNotIn(private_test_note, names)
                self.assertNotIn('common/files/JamesDSPManagerThePBone.apk', names)
                self.assertNotIn('common/files/JamesDSPManager.apk', names)
                self.assertNotIn('common/files/dual-entry-arm64/libjamesdsp.so', names)
                self.assertNotIn('common/files/JamesDSP/', '\n'.join(names))
                self.assertNotIn('LightningDSP_banner.png', names)
                self.assertNotIn('JDSP_banner.png', names)
                self.assertEqual(archive.getinfo(package.DRIVER).external_attr >> 16, 0o100644)
                self.assertEqual(archive.getinfo(package.HELPER).external_attr >> 16, 0o100755)

    def test_distribution_metadata_and_ci_match_the_rebrand_release(self):
        props = (ROOT / 'module.prop').read_text()
        self.assertIn('id=ainur_lightningdsp\n', props)
        self.assertIn('updateJson=https://raw.githubusercontent.com/zahahah/LightningDSP/master/update.json\n', props)
        self.assertIn(f'version={package.VERSION}\n', props)
        self.assertIn(f'versionCode={package.VERSION_CODE}\n', props)
        update = json.loads((ROOT / 'update.json').read_text())
        # The release-event workflow is responsible for verifying publication.
        # Host packaging can run before or after that workflow advances the feed.
        from update_stable_feed import validate_current_feed
        stable_version, stable_code = validate_current_feed(update)
        self.assertLessEqual(stable_code, package.VERSION_CODE)
        if stable_code == package.VERSION_CODE:
            self.assertEqual(stable_version, package.VERSION)
        experiment = (ROOT / '.github/workflows/main-module-artifacts.yml').read_text()
        self.assertIn('dist/LightningDSP-${{ env.MODULE_VERSION }}.zip', experiment)
        self.assertNotIn(f'dist/LightningDSP-{package.APP_VERSION}.apk', experiment)
        self.assertIn("Path('common/files/LightningDSP.apk').read_bytes()", experiment)
        self.assertIn('name: LightningDSP-${{ env.MODULE_VERSION }}-${{ github.sha }}', experiment)
        # Previously distributed prototypes may remain installed; keep upgrades possible.
        self.assertGreater(package.VERSION_CODE, 184)
        self.assertGreater(package.APP_CODE, 105)
        workflow = (ROOT / '.github/workflows/pixel-native-control-v4.yml').read_text()
        self.assertIn('ldsp-rebrand]', workflow)
        self.assertLess(workflow.index('native-control/ldsp-candidate.json'),
                        workflow.index('native-control/v6-candidate.json'))
        self.assertIn('python3 tools/package_lightningdsp.py', workflow)

    def test_installer_minimum_api_matches_native_payload_floor(self):
        customize = (ROOT / 'customize.sh').read_text()
        self.assertIn('\nMINAPI=34\n', customize)

    def test_release_notes_match_the_packaged_versions_and_requirements(self):
        version = package.VERSION.removeprefix('v')
        notes = (ROOT / f'docs/release-{version}.md').read_text()
        self.assertTrue(notes.startswith(f'# LightningDSP {version}\n'))
        self.assertIn(f'Module **{version} ({package.VERSION_CODE})**', notes)
        self.assertIn(f'Root app **{package.APP_VERSION} ({package.APP_CODE})**', notes)
        self.assertIn('Android 14/API 34', notes)
        self.assertIn('mounting metamodule', notes)
        self.assertIn('compatible Vector/LSPosed framework', notes)

    def test_kernelsu_catalog_metadata_points_to_public_module_docs(self):
        metadata = (ROOT / 'module.yaml').read_text()
        self.assertIn('schemaVersion: 1', metadata)
        self.assertIn('id: ainur_lightningdsp', metadata)
        self.assertIn('description: README.md', metadata)

    def test_integrated_app_metadata_matches_the_signed_release_build(self):
        manifest = json.loads((ROOT / package.CANDIDATE).read_text())
        self.assertEqual(len(manifest['notes']), 4)
        self.assertFalse(any(any(token in note.lower() for token in
                                 ('beta ', 'module test', 'pstore', 'test 41'))
                             for note in manifest['notes']))
        app = manifest['artifacts']['app']
        apk = ROOT / package.APP
        self.assertEqual(app['versionName'], package.APP_VERSION)
        self.assertEqual(app['versionCode'], package.APP_CODE)
        self.assertEqual(app['variant'], 'root')
        self.assertEqual(app['abi'], 'universal')
        self.assertEqual(app['sha256'], sha256(apk.read_bytes()).hexdigest())
        self.assertEqual(app['sizeBytes'], apk.stat().st_size)
        self.assertEqual(app['signerSha256'], package.TRUSTED_APK_SIGNER)
        self.assertEqual(manifest['appSource']['commit'], package.APP_SOURCE_COMMIT)
        self.assertFalse(manifest['appSource']['builtFromWorkingTree'])
        self.assertEqual(app['sourceCommit'], package.APP_SOURCE_COMMIT)
        self.assertEqual((ROOT / 'common/files/LightningDSP.apk.meta').read_text(),
                         f'versionCode={package.APP_CODE}\n')
        self.assertIn(f'Installing LightningDSP {package.APP_VERSION} root universal app',
                      (ROOT / 'common/install.sh').read_text())
        provenance = json.loads((ROOT / package.PROVENANCE).read_text())
        # The package manifest must carry the exact pair approved by its build report.
        for kind in ('driver', 'helper'):
            self.assertEqual(manifest['artifacts'][kind]['sha256'],
                             provenance['artifacts'][kind]['sha256'])

    def test_packager_rejects_inconsistent_app_source_provenance(self):
        original = json.loads((ROOT / package.CANDIDATE).read_text())
        for field in ('appSource', 'artifact'):
            with self.subTest(field=field), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                (root / 'native-control').mkdir()
                manifest = json.loads(json.dumps(original))
                manifest['state'] = 'ready-for-package'
                if field == 'appSource':
                    manifest['appSource']['commit'] = '0' * 40
                else:
                    manifest['artifacts']['app']['sourceCommit'] = '0' * 40
                (root / package.CANDIDATE).write_text(json.dumps(manifest))
                provenance = json.loads((ROOT / package.PROVENANCE).read_text())
                provenance['source']['commit'] = manifest['nativeSource']['commit']
                provenance['minimumAndroidApi'] = 34
                (root / package.PROVENANCE).write_text(json.dumps(provenance))
                with self.assertRaisesRegex(ValueError, 'app source/provenance pin mismatch'):
                    package.verify_candidate(root)

    def test_previous_signed_app_cannot_package_new_background_start_script(self):
        signer = f'Signer #1 certificate SHA-256 digest: {package.TRUSTED_APK_SIGNER}'
        badging = f"package: name='{package.APP_PACKAGE}' versionCode='{package.APP_CODE}' versionName='{package.APP_VERSION}'"
        # An otherwise signed/versioned APK must still implement the startup action.
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / 'previous.apk'
            with ZipFile(apk, 'w') as archive:
                archive.writestr('classes.dex', b'previous app without the startup handler')
                for abi in ('arm64-v8a', 'armeabi-v7a', 'x86', 'x86_64'):
                    archive.writestr(f'lib/{abi}/libtest.so', b'fixture')
            with patch.object(package.subprocess, 'check_output', side_effect=[signer, badging]):
                with self.assertRaisesRegex(ValueError, 'lacks background startup support'):
                    package.verify_apk(apk)

    def test_background_start_action_must_be_in_executable_dex_not_an_asset(self):
        signer = f'Signer #1 certificate SHA-256 digest: {package.TRUSTED_APK_SIGNER}'
        badging = f"package: name='{package.APP_PACKAGE}' versionCode='{package.APP_CODE}' versionName='{package.APP_VERSION}'"
        for entry, supported in [('assets/startup.txt', False), ('classes2.dex', True)]:
            with self.subTest(entry=entry), tempfile.TemporaryDirectory() as tmp:
                apk = Path(tmp) / 'fixture.apk'
                with ZipFile(apk, 'w') as archive:
                    archive.writestr(entry, b'com.lightning.dsp.root.service.START_BACKGROUND')
                    for abi in ('arm64-v8a', 'armeabi-v7a', 'x86', 'x86_64'):
                        archive.writestr(f'lib/{abi}/libtest.so', b'fixture')
                with patch.object(package.subprocess, 'check_output', side_effect=[signer, badging]):
                    if supported:
                        package.verify_apk(apk)
                    else:
                        with self.assertRaisesRegex(ValueError, 'lacks background startup support'):
                            package.verify_apk(apk)

    def test_unrelated_branch_cannot_package_lightningdsp(self):
        with tempfile.TemporaryDirectory() as tmp, \
                patch.object(package, 'verify_candidate', return_value={}), \
                patch.object(package.subprocess, 'check_output', return_value='unrelated-feature'):
            output = Path(tmp) / 'candidate.zip'
            with self.assertRaisesRegex(ValueError, 'limited to master or ldsp-rebrand'):
                package.build(output, ROOT)
            self.assertFalse(output.exists())

    def test_module_manager_does_not_advertise_obsolete_banner(self):
        self.assertNotRegex((ROOT / 'module.prop').read_text(), r'(?m)^banner=')
        self.assertNotIn('JDSP_banner.png', package.payloads())
        self.assertNotIn('LightningDSP_banner.png', package.payloads())

    def test_control_helper_has_a_runtime_copy_outside_installer_cleanup_tree(self):
        entries = package.payloads()
        self.assertIn(package.RUNTIME_HELPER, entries)
        self.assertEqual(entries[package.RUNTIME_HELPER], 0o100755)
        packaged_source = package.payload_source(ROOT, package.RUNTIME_HELPER)
        provenance_source = ROOT / package.HELPER
        self.assertEqual(packaged_source, provenance_source)
        self.assertEqual(packaged_source.read_bytes(), provenance_source.read_bytes())

    def test_fusion_idle_test_cannot_use_stable_branch_or_unpinned_app(self):
        branch = 'test/issue-5-fusion-idle'
        manifest = {'appSource': {'branch': 'fix/issue-5-fusion-idle-suspend',
                                  'commit': package.APP_SOURCE_COMMIT}}
        package.verify_distribution_branch(branch, manifest)
        with self.assertRaises(ValueError):
            package.verify_distribution_branch('master', manifest)
        with self.assertRaises(ValueError):
            package.verify_distribution_branch(branch, {'appSource': {'branch': 'master'}})

    def test_experimental_distribution_is_exact_branch_and_source_bound(self):
        manifest = {'appSource': {'branch': 'global-output-experiment'}}
        with patch.object(package, 'VERSION', 'v6.7.1-focused-session-test-42'):
            package.verify_distribution_branch('global-output-experiment', manifest)
            for branch, source in [('master', manifest), ('another-experiment', manifest),
                                   ('global-output-experiment', {'appSource': {'branch': 'master'}})]:
                with self.subTest(branch=branch, source=source), self.assertRaises(ValueError):
                    package.verify_distribution_branch(branch, source)
        with patch.object(package, 'VERSION', 'v6.7.1-mixers-test-3'):
            with self.assertRaises(ValueError):
                package.verify_distribution_branch('global-output-experiment', manifest)
        with patch.object(package, 'VERSION', 'v6.7.1-beta-5'):
            package.verify_distribution_branch('master', {})
            with self.assertRaises(ValueError):
                package.verify_distribution_branch('global-output-experiment', manifest)


if __name__ == '__main__':
    unittest.main()
