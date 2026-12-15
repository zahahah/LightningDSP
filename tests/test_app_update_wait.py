import os
import pathlib
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class AppUpdateWaitTests(unittest.TestCase):
    def synchronized_clock(self, root):
        # Advance the shell's polling clock only after the PM mock is running.
        # This tests the limit without depending on scheduling within one second.
        clock = root / 'sleep'
        clock.write_text('#!/bin/sh\n'
                         'until [ -e "$TMPDIR/pm-started" ]; do /bin/sleep 0.02; done\n'
                         '/bin/sleep 0.1\n')
        clock.chmod(0o755)

    def run_wait(self, pm_body, keys=None, limit=30):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            self.synchronized_clock(root)
            pm = root / 'pm'
            pm.write_text('#!/bin/sh\ntouch "$TMPDIR/pm-started"\n' + pm_body)
            pm.chmod(0o755)
            getevent = root / 'getevent'
            getevent.write_text('#!/bin/sh\n' + (keys or '/bin/sleep 3\n'))
            getevent.chmod(0o755)
            source = (ROOT / 'lightningdsp_app.sh').read_text()
            funcs = source[source.index('app_pm_wait()'):source.index('app_pm_query()')]
            result = subprocess.run(['sh', '-c', '''
ui_print() { echo "$1"; }
log() { echo "$1" >> "$TMPDIR/log"; }
''' + funcs + f'\napp_pm_wait {limit} install\n'],
                env={**os.environ, 'TMPDIR': tmp, 'PM_CMD': str(pm),
                     'PATH': f"{root}:{os.environ['PATH']}",
                     'GETEVENT_BIN': str(getevent), 'LDSP_FLASH_INSTALL': '1'},
                text=True, capture_output=True, timeout=30)
            return result

    def test_completed_command_preserves_output_and_status(self):
        result = self.run_wait('echo Success; exit 0\n')
        self.assertEqual(result.returncode, 0)
        self.assertIn('Success', result.stdout)

    def test_package_manager_stdout_is_pipe_not_installer_file(self):
        result = self.run_wait('test -p /dev/fd/1 || exit 42\necho Success\n')
        self.assertEqual(result.returncode, 0)
        self.assertIn('Success', result.stdout)

    def test_timeout_reports_uncertainty_without_waiting_for_worker(self):
        result = self.run_wait('/bin/sleep 3; echo Success\n', limit=1)
        self.assertEqual(result.returncode, 125)
        self.assertIn('Android may still finish', result.stderr)
        self.assertIn('/sdcard/LightningDSP.apk', result.stderr)

    def test_volume_down_skips_only_the_wait(self):
        result = self.run_wait('/bin/sleep 3; echo Success\n',
                               'until [ -e "$TMPDIR/pm-started" ]; do /bin/sleep 0.02; done\necho "KEY_VOLUMEDOWN DOWN"; /bin/sleep 3\n')
        self.assertEqual(result.returncode, 125)
        self.assertIn('Skipped waiting', result.stderr)

    def test_query_timeout_never_becomes_a_fresh_install(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            self.synchronized_clock(root)
            (root / 'LightningDSP.apk').write_text('apk')
            pm = root / 'pm'
            pm.write_text('#!/bin/sh\necho "$*" >>"$MODPATH/calls"\ntouch "$TMPDIR/pm-started"\n/bin/sleep 3\n')
            pm.chmod(0o755)
            result = subprocess.run(['sh', str(ROOT / 'lightningdsp_app.sh')],
                env={**os.environ, 'MODPATH': tmp, 'TMPDIR': tmp,
                     'PATH': f"{root}:{os.environ['PATH']}",
                     'LDSP_PM_CMD': str(pm), 'LDSP_FLASH_INSTALL': '1',
                     'LDSP_PM_QUERY_SECONDS': '1', 'LDSP_APP_WAIT_KEYS': '0'},
                text=True, capture_output=True, timeout=30)
            self.assertEqual(result.returncode, 125)
            self.assertEqual((root / 'calls').read_text(), 'list packages\n')
            self.assertIn('/sdcard/LightningDSP.apk', result.stdout)


if __name__ == '__main__':
    unittest.main()
