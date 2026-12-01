#!/usr/bin/env python3
"""Record inspected, already imported legacy driver artifacts; never compile or execute them."""
import argparse
import json
from pathlib import Path
import subprocess
import package_lightningdsp as package


def prepare(root, source_commit, readelf):
    artifacts = {}
    for abi, path_name in package.LEGACY_DRIVERS.items():
        path = root / path_name
        dynamic = subprocess.check_output([readelf, '--dynamic', '--wide', str(path)], text=True)
        needed, sonames, nodelete = package.elf_gate.dynamic_info(dynamic)
        artifacts[abi] = {
            'path': path_name, 'sha256': package.digest(path), 'sizeBytes': path.stat().st_size,
            'direct_dt_needed': needed, 'soname': sonames, 'nodelete': nodelete,
        }
    document = {
        'state': 'elf-validated-runtime-unverified', 'minimumAndroidApi': 34,
        'sourceCommit': source_commit, 'artifacts': artifacts,
    }
    # Validate in a temporary directory so an invalid input cannot replace the
    # last accepted provenance. Symlinks are local inspection inputs, not ZIP entries.
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        for path_name in package.LEGACY_DRIVERS.values():
            destination = stage / path_name
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.symlink_to((root / path_name).resolve())
        manifest = stage / package.LEGACY_MANIFEST
        manifest.parent.mkdir(parents=True, exist_ok=True)
        manifest.write_text(json.dumps(document))
        package.verify_legacy_candidate(stage, readelf)
    target = root / package.LEGACY_MANIFEST
    target.parent.mkdir(parents=True, exist_ok=True)
    temporary = target.with_suffix('.json.tmp')
    temporary.write_text(json.dumps(document, indent=2) + '\n')
    temporary.replace(target)
    return document


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=package.ROOT)
    parser.add_argument('--source-commit', required=True)
    parser.add_argument('--readelf', required=True)
    args = parser.parse_args()
    prepare(args.root, args.source_commit, args.readelf)
    print('Legacy artifacts inspected; OEM runtime compatibility remains unverified.')
