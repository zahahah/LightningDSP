from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class MixerExperimentArtifactTests(unittest.TestCase):
    def test_workflow_is_branch_limited_and_artifact_only(self):
        workflow = (ROOT / '.github/workflows/main-module-artifacts.yml').read_text()
        self.assertIn("github.repository == 'zahahah/LightningDSP'", workflow)
        self.assertIn("github.ref == 'refs/heads/master'", workflow)
        self.assertIn('contents: read', workflow)
        self.assertNotIn('contents: write', workflow)
        self.assertNotIn('gh-release', workflow)
        self.assertNotIn('tags:', workflow)
        self.assertIn('actions/upload-artifact@v4', workflow)
        self.assertIn('python3 tools/package_lightningdsp.py', workflow)
        self.assertIn("archive.read('common/files/LightningDSP.apk') ==", workflow)
        self.assertIn('dist/RELEASE-NOTES.md', workflow)

    def test_public_notes_do_not_promise_universal_host_compatibility(self):
        version = next(line.split('=', 1)[1].removeprefix('v')
                       for line in (ROOT / 'module.prop').read_text().splitlines()
                       if line.startswith('version='))
        notes = (ROOT / f'docs/release-{version}.md').read_text()
        self.assertIn('for verified HIDL audio hosts', notes)
        self.assertIn('Device firmware determines which audio paths and hooks are available', notes)


if __name__ == '__main__':
    unittest.main()
