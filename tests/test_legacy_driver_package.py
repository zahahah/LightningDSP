import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import package_lightningdsp as package


class LegacySelectionTests(unittest.TestCase):
    def fixture(self, root, abi='armv7', opt_in=False):
        module = root / 'module'
        (module / 'native-control').mkdir(parents=True)
        (module / package.LEGACY_MANIFEST).write_text('{}')
        if opt_in:
            (module / 'native-control/legacy-arm64-opt-in').touch()
        script = module / 'legacy-driver-select.sh'
        script.write_bytes((ROOT / script.name).read_bytes())
        proc = root / 'proc/123'
        (proc / 'exe').parent.mkdir(parents=True)
        (proc / 'exe').symlink_to('/vendor/bin/hw/android.hardware.audio.service.mediatek')
        (proc / 'maps').write_text('/vendor/' + ('lib' if abi == 'armv7' else 'lib64') + '/libeffects.so\n')
        tools = {}
        for name, body in {
            'lshal': 'echo "DM,FC Y android.hardware.audio.effect@7.0::IEffectsFactory/default 0/8 123"',
            'timeout': 'shift; exec "$@"',
            'od': 'echo "' + ('7f454c4601010100000000000000000003002800' if abi == 'armv7'
                             else '7f454c460201010000000000000000000300b700') + '"',
            'getprop': 'echo 34',
        }.items():
            tool = root / name
            tool.write_text('#!/bin/sh\n' + body + '\n')
            tool.chmod(0o755)
            tools['LDSP_' + name.upper() + '_BIN'] = str(tool)
        env = {**os.environ, **tools, 'LDSP_PROC_ROOT': str(root / 'proc')}
        return module, script, env

    def run_script(self, script, env):
        return subprocess.run(['sh', str(script)], env=env, text=True,
                              capture_output=True, timeout=10)

    def test_verified_hidl32_selects_armv7_and_hidl64_requires_opt_in(self):
        for abi, opt_in, expected in (
                ('armv7', False, 'legacy-armv7\n'),
                ('arm64', False, ''),
                ('arm64', True, 'legacy-arm64\n')):
            with self.subTest(abi=abi, opt_in=opt_in), tempfile.TemporaryDirectory() as tmp:
                _, script, env = self.fixture(Path(tmp), abi, opt_in)
                result = self.run_script(script, env)
                self.assertEqual(expected, result.stdout, result.stderr)

    def test_wrong_api_loader_ambiguous_server_and_client_only_fail_closed(self):
        for case in ('api', 'loader', 'ambiguous', 'client_only', 'missing_manifest'):
            with self.subTest(case=case), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                module, script, env = self.fixture(root, 'arm64', True)
                if case == 'api':
                    Path(env['LDSP_GETPROP_BIN']).write_text('#!/bin/sh\necho 35\n')
                elif case == 'loader':
                    (root / 'proc/123/maps').write_text('/vendor/lib/libeffects.so\n')
                elif case == 'ambiguous':
                    path = Path(env['LDSP_LSHAL_BIN'])
                    path.write_text(path.read_text() + 'echo "DM,FC Y android.hardware.audio.effect@6.0::IEffectsFactory/default 0/8 124"\n')
                elif case == 'client_only':
                    Path(env['LDSP_LSHAL_BIN']).write_text('#!/bin/sh\necho "FC ? android.hardware.audio.effect@7.0::IEffectsFactory/default N/A N/A 123"\n')
                else:
                    (module / package.LEGACY_MANIFEST).unlink()
                self.assertNotEqual(0, self.run_script(script, env).returncode)

    def test_installer_keeps_abi_paths_and_boot_does_not_rewrite_legacy_profile(self):
        source = (ROOT / 'common/install.sh').read_text()
        self.assertIn('legacy-driver-select.sh', source)
        self.assertIn('legacy-armv7|legacy-arm64)', source)
        self.assertIn('rm -f "$MODPATH/.AIDL" "$MODPATH/.DUAL_ENTRY"', source)
        self.assertIn('legacy-arm64) CONFIG_LIBDIR=lib64', source)
        post = (ROOT / 'post-fs-data.sh').read_text()
        self.assertIn('[ ! -f "$MODPATH/.LEGACY_ONLY" ]; then', post)
        self.assertIn('legacy_profile_requires_normal_boot', post)
        service = (ROOT / 'service.sh').read_text()
        self.assertIn('if [ ! -f "$MODPATH/.LEGACY_ONLY" ] && {', service)
        self.assertIn('[ -f "$MODPATH/.LEGACY_ONLY" ] || mount_apex', service)

    def test_missing_server_pid_uses_unique_verified_armv7_host_not_lshal_client_pid(self):
        target = 'android.hardware.audio.effect@6.0::IEffectsFactory/default'
        vendor_host = '/vendor/bin/hw/android.hardware.audio.service.mediatek'
        for case in ('ok', 'multiple_clients', 'no_registration', 'ambiguous_registration',
                     'other_executable', 'duplicate_host', 'elf64',
                     'wrong_loader', 'client_only', 'lshal_failed'):
            with self.subTest(case=case), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                _, script, env = self.fixture(root, 'arm64' if case == 'elf64' else 'armv7')
                rows = [f'DM,FC Y {target} 0/8 N/A', f'FC ? {target} N/A N/A 123']
                if case == 'no_registration':
                    rows.pop(0)
                if case == 'ambiguous_registration':
                    rows.append('DM Y android.hardware.audio.effect@7.0::IEffectsFactory/default N/A N/A')
                if case == 'multiple_clients':
                    rows.append(f'FC ? {target} N/A N/A 124')
                if case == 'client_only':
                    rows = [f'FC ? {target} N/A N/A 123']
                Path(env['LDSP_LSHAL_BIN']).write_text(
                    '#!/bin/sh\n' + ''.join(f'echo "{row}"\n' for row in rows) +
                    ('exit 124\n' if case == 'lshal_failed' else ''))
                executable = root / 'proc/123/exe'
                if case != 'other_executable':
                    executable.unlink()
                    executable.symlink_to(vendor_host)
                else:
                    executable.unlink()
                    executable.symlink_to('/system/bin/other-service')
                if case == 'duplicate_host':
                    (root / 'proc/124').mkdir()
                    (root / 'proc/124/exe').symlink_to(vendor_host)
                    (root / 'proc/124/maps').write_text('/vendor/lib/libeffects.so\n')
                if case == 'wrong_loader':
                    (root / 'proc/123/maps').write_text('/vendor/lib64/libeffects.so\n')
                result = self.run_script(script, env)
                expected = case in ('ok', 'multiple_clients')
                self.assertEqual('legacy-armv7\n' if expected else '', result.stdout)
                self.assertEqual(expected, result.returncode == 0, result.stderr)


class LegacyPackagingTests(unittest.TestCase):
    def fixture(self, root):
        artifacts = {}
        for abi, path in package.LEGACY_DRIVERS.items():
            target = root / path
            target.parent.mkdir(parents=True)
            header = bytearray(20)
            header[:6] = b'\x7fELF' + bytes([1 if abi == 'armv7' else 2, 1])
            header[16:18] = b'\x03\x00'
            header[18:20] = b'\x28\x00' if abi == 'armv7' else b'\xb7\x00'
            target.write_bytes(header)
            artifacts[abi] = dict(path=path, sha256=package.digest(target), sizeBytes=20,
                                  direct_dt_needed=['libc.so', 'liblog.so'],
                                  soname=['lightningdsplib.so'], nodelete=False)
        manifest = root / package.LEGACY_MANIFEST
        manifest.parent.mkdir(parents=True)
        manifest.write_text(json.dumps(dict(state='elf-validated-runtime-unverified',
            minimumAndroidApi=34, sourceCommit='a' * 40, artifacts=artifacts)))
        return artifacts

    def test_optional_bundle_is_absent_by_default_but_rejects_untracked_binary(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            package.verify_legacy_candidate(root, 'unused')
            target = root / package.LEGACY_DRIVERS['armv7']
            target.parent.mkdir(parents=True)
            target.touch()
            with self.assertRaisesRegex(ValueError, 'provenance'):
                package.verify_legacy_candidate(root, 'unused')

    def test_optional_bundle_validates_both_abis_and_export_surface(self):
        for case in ('ok', 'wrong_abi', 'binder_dependency', 'extra_export', 'hash'):
            with self.subTest(case=case), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                self.fixture(root)
                dynamic = '(NEEDED) [libc.so]\n(NEEDED) [liblog.so]\n(SONAME) [lightningdsplib.so]'
                symbols = '1: 000000 120 OBJECT GLOBAL DEFAULT 12 AELI'
                if case == 'binder_dependency': dynamic += '\n(NEEDED) [libbinder_ndk.so]'
                if case == 'extra_export': symbols += '\n2: 00000 12 FUNC GLOBAL DEFAULT 12 createEffect'
                if case == 'wrong_abi':
                    target = root / package.LEGACY_DRIVERS['armv7']
                    data = bytearray(target.read_bytes()); data[4] = 2; target.write_bytes(data)
                    manifest = json.loads((root / package.LEGACY_MANIFEST).read_text())
                    manifest['artifacts']['armv7']['sha256'] = package.digest(target)
                    (root / package.LEGACY_MANIFEST).write_text(json.dumps(manifest))
                if case == 'hash':
                    (root / package.LEGACY_DRIVERS['arm64']).write_bytes(b'wrong')
                with patch.object(package.subprocess, 'check_output',
                                  side_effect=lambda args, **kw: dynamic if '--dynamic' in args else symbols):
                    if case == 'ok': package.verify_legacy_candidate(root, 'readelf')
                    else:
                        with self.assertRaises(ValueError):
                            package.verify_legacy_candidate(root, 'readelf')

    def test_optional_payloads_are_included_only_as_a_pair(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.assertNotIn(package.LEGACY_MANIFEST, package.payloads(root))
            self.fixture(root)
            result = package.payloads(root)
            self.assertIn('legacy-driver-select.sh', result)
            for path in package.LEGACY_DRIVERS.values(): self.assertIn(path, result)
            self.assertNotIn('native-control/legacy-arm64-opt-in', result)
            (root / 'native-control/legacy-arm64-opt-in').touch()
            self.assertIn('native-control/legacy-arm64-opt-in', package.payloads(root))


if __name__ == '__main__':
    unittest.main()
