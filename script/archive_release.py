#!/usr/bin/env python3
"""Archive a verified normal METATRON ZIP and retain the latest two managed versions."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import plistlib
import re
import shutil
import subprocess
import tempfile

MARKER = '.metatron-release.json'
IDENTIFIER = 'local.metatron.app'
VERSION = re.compile(r'^\d+\.\d+\.\d+$')


def digest(path):
    value = hashlib.sha256()
    with path.open('rb') as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b''):
            value.update(chunk)
    return value.hexdigest()


def managed_versions(root):
    versions = []
    for folder in root.iterdir():
        try:
            if folder.is_symlink() or not folder.is_dir() or not VERSION.fullmatch(folder.name):
                continue
            entries = list(folder.iterdir())
            allowed = {MARKER, 'METATRON.zip', 'SHA256SUMS.txt', 'PROVENANCE.json'}
            if any(p.name not in allowed or p.is_symlink() or not p.is_file() for p in entries):
                continue
            marker, archive = folder / MARKER, folder / 'METATRON.zip'
            if not marker.is_file() or not archive.is_file():
                continue
            record = json.loads(marker.read_text())
            if (isinstance(record, dict) and record.get('identifier') == IDENTIFIER and record.get('version') == folder.name
                    and record.get('sha256') == digest(archive)):
                versions.append(folder)
        except (OSError, ValueError):
            continue
    return sorted(versions, key=lambda p: tuple(map(int, p.name.split('.'))))


def retain_latest(root):
    versions = managed_versions(root)
    removed = []
    for folder in versions[:-2]:
        # Only immediate, nonsymlink version directories with matching ownership evidence.
        if folder.parent.resolve() != root.resolve() or folder.is_symlink():
            raise ValueError('Unsafe archive location')
        shutil.rmtree(folder)
        removed.append(folder.name)
    return {'kept': [p.name for p in versions[-2:]], 'removed': removed}


def archive_release(archive, root, metadata=None):
    import zipfile
    archive = archive.resolve(strict=True)
    with zipfile.ZipFile(archive) as package:
        for entry in package.infolist():
            path = PurePosixPath(entry.filename)
            if path.is_absolute() or '..' in path.parts or not path.parts or path.parts[0] != 'METATRON.app':
                raise ValueError('Unexpected ZIP member')
        info = plistlib.loads(package.read('METATRON.app/Contents/Info.plist'))
    version = info.get('CFBundleShortVersionString', '')
    if not VERSION.fullmatch(version) or info.get('CFBundleIdentifier') != IDENTIFIER or info.get('MetatronReviewBuild'):
        raise ValueError('Only a normal release bundle may be archived')
    with tempfile.TemporaryDirectory(prefix='metatron-archive-verify-') as check:
        subprocess.run(['/usr/bin/ditto', '-x', '-k', str(archive), check], check=True)
        subprocess.run(['/usr/bin/codesign', '--verify', '--deep', '--strict', str(Path(check) / 'METATRON.app')], check=True)
    root.mkdir(parents=True, exist_ok=True)
    root = root.resolve()
    target = root / version
    sha = digest(archive)
    if target.exists() or target.is_symlink():
        if target not in managed_versions(root) or digest(target / 'METATRON.zip') != sha:
            raise ValueError('Refusing to replace an existing version with different or unmanaged files')
        return retain_latest(root)
    stage = Path(tempfile.mkdtemp(prefix='.release-', dir=root))
    try:
        shutil.copy2(archive, stage / 'METATRON.zip')
        (stage / 'SHA256SUMS.txt').write_text(sha + '  METATRON.zip\n')
        (stage / MARKER).write_text(json.dumps({'identifier': IDENTIFIER, 'version': version, 'build': info['CFBundleVersion'], 'sha256': sha}, indent=2) + '\n')
        if metadata:
            shutil.copy2(metadata, stage / 'PROVENANCE.json')
        os.rename(stage, target)
    finally:
        if stage.exists():
            shutil.rmtree(stage)
    return retain_latest(root)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--root', required=True, type=Path)
    parser.add_argument('--metadata', type=Path)
    args = parser.parse_args()
    print(json.dumps(archive_release(args.archive, args.root, args.metadata), indent=2))
