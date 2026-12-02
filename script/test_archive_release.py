import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from archive_release import IDENTIFIER, MARKER, retain_latest


class ReleaseRetentionTests(unittest.TestCase):
    def test_keeps_two_newest_managed_versions_and_preserves_foreign_content(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            for version in ['2.3.2', '2.3.3', '2.3.10']:
                path = root / version
                path.mkdir()
                data = ('package-' + version).encode()
                (path / 'METATRON.zip').write_bytes(data)
                (path / MARKER).write_text(json.dumps({'identifier': IDENTIFIER, 'version': version, 'sha256': hashlib.sha256(data).hexdigest()}))
            foreign = root / '1.0.0'
            foreign.mkdir()
            (foreign / 'notes.txt').write_text('keep')
            alias = root / '9.9.9'
            alias.symlink_to(root / '2.3.10', target_is_directory=True)
            result = retain_latest(root)
            self.assertEqual(result, {'kept': ['2.3.3', '2.3.10'], 'removed': ['2.3.2']})
            self.assertTrue((foreign / 'notes.txt').exists())
            self.assertTrue(alias.is_symlink())
            self.assertTrue((root / '2.3.10/METATRON.zip').exists())

    def test_notes_inside_an_old_version_and_invalid_markers_are_preserved(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            for version in ['1.0.0', '2.0.0', '3.0.0', '4.0.0']:
                path = root / version
                path.mkdir()
                data = version.encode()
                (path / 'METATRON.zip').write_bytes(data)
                (path / MARKER).write_text(json.dumps({'identifier': IDENTIFIER, 'version': version, 'sha256': hashlib.sha256(data).hexdigest()}))
            (root / '1.0.0/notes.txt').write_text('user notes')
            (root / '2.0.0' / MARKER).write_text('[]')
            self.assertEqual(retain_latest(root), {'kept': ['3.0.0', '4.0.0'], 'removed': []})
            self.assertEqual((root / '1.0.0/notes.txt').read_text(), 'user notes')
            self.assertTrue((root / '1.0.0/METATRON.zip').exists())

    def test_unreadable_foreign_version_does_not_abort_retention(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            foreign = root / '1.0.0'
            foreign.mkdir()
            foreign.chmod(0)
            try:
                self.assertEqual(retain_latest(root), {'kept': [], 'removed': []})
            finally:
                foreign.chmod(0o700)
            self.assertTrue(foreign.is_dir())

    def test_changed_archive_is_not_authorized_for_deletion(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            path = root / '1.0.0'
            path.mkdir()
            (path / 'METATRON.zip').write_bytes(b'changed')
            (path / MARKER).write_text(json.dumps({'identifier': IDENTIFIER, 'version': '1.0.0', 'sha256': 'incorrect'}))
            self.assertEqual(retain_latest(root), {'kept': [], 'removed': []})
            self.assertTrue((path / 'METATRON.zip').exists())


if __name__ == '__main__':
    unittest.main()
