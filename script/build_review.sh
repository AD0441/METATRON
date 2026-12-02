#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REVIEW_DIR="${METATRON_REVIEW_DESTINATION:-$ROOT_DIR/../Candidata}"
REVIEW_APP="$REVIEW_DIR/METATRON Revisión.app"
REVIEW_VERSION="$(python3 - "$ROOT_DIR/Resources/Info.plist" <<'PYVERSION'
import plistlib,sys
p=plistlib.load(open(sys.argv[1],'rb'));print(p['CFBundleShortVersionString']+'-b'+p['CFBundleVersion'])
PYVERSION
)"
LOCAL_REVIEW_DIR="${METATRON_REVIEW_APP_DIRECTORY:-$HOME/Library/Application Support/METATRON-Revision-Calidad/$REVIEW_VERSION}"
LOCAL_REVIEW_APP="$LOCAL_REVIEW_DIR/METATRON Revisión.app"
if [[ -e "$REVIEW_APP" || -L "$REVIEW_APP" || -e "$LOCAL_REVIEW_APP" || -L "$LOCAL_REVIEW_APP" || -e "$REVIEW_DIR/Perfil" || -L "$REVIEW_DIR/Perfil" ]]; then
  echo "La candidata ya existe. Consérvala o elige otro METATRON_REVIEW_DESTINATION." >&2
  exit 2
fi
mkdir -p "$REVIEW_DIR" "$LOCAL_REVIEW_DIR"
# Compile and verify the normal bundle without registering it or stopping any app.
METATRON_REGISTER_BUILD=0 "$ROOT_DIR/script/build_and_run.sh" --build-only
REVIEW_STAGE="$(mktemp -d "$REVIEW_DIR/.review-stage.XXXXXX")"
REVIEW_CHECK="$(mktemp -d "${TMPDIR:-/tmp}/metatron-review-check.XXXXXX")"
trap 'rm -rf -- "$REVIEW_STAGE" "$REVIEW_CHECK"' EXIT
/usr/bin/ditto "$ROOT_DIR/dist/METATRON.app" "$REVIEW_STAGE/METATRON Revisión.app"
python3 - "$REVIEW_STAGE/METATRON Revisión.app" <<'PY'
from pathlib import Path
import plistlib, shutil, sys
app=Path(sys.argv[1]); p=app/'Contents/Info.plist'; info=plistlib.loads(p.read_bytes())
info.update(CFBundleIdentifier='local.metatron.review', CFBundleName='METATRON Revisión', CFBundleDisplayName='METATRON Revisión', MetatronReviewBuild=True)
for key in ('NSServices','CFBundleDocumentTypes','CFBundleURLTypes','UTExportedTypeDeclarations','UTImportedTypeDeclarations'):
    info.pop(key,None)
p.write_bytes(plistlib.dumps(info))
metadata=app/'Contents/Resources/Metadata.appintents'
if metadata.exists(): shutil.rmtree(metadata)
PY
/usr/bin/xattr -dr com.apple.FinderInfo "$REVIEW_STAGE/METATRON Revisión.app" 2>/dev/null || true
/usr/bin/xattr -dr com.apple.ResourceFork "$REVIEW_STAGE/METATRON Revisión.app" 2>/dev/null || true
/usr/bin/codesign --force --deep --sign - "$REVIEW_STAGE/METATRON Revisión.app"
/usr/bin/codesign --verify --deep --strict "$REVIEW_STAGE/METATRON Revisión.app"
/usr/bin/ditto -c -k --keepParent --norsrc --noextattr "$REVIEW_STAGE/METATRON Revisión.app" "$REVIEW_DIR/METATRON-candidata.zip"
/usr/bin/ditto -x -k "$REVIEW_DIR/METATRON-candidata.zip" "$REVIEW_CHECK"
/usr/bin/codesign --verify --deep --strict "$REVIEW_CHECK/METATRON Revisión.app"
python3 - "$REVIEW_CHECK/METATRON Revisión.app" <<'PY'
from pathlib import Path
import plistlib,sys
app=Path(sys.argv[1]); p=plistlib.loads((app/'Contents/Info.plist').read_bytes())
assert p['CFBundleIdentifier']=='local.metatron.review' and p['MetatronReviewBuild'] is True
assert not any(k in p for k in ('NSServices','CFBundleDocumentTypes','CFBundleURLTypes'))
assert not (app/'Contents/Resources/Metadata.appintents').exists()
print('Review ZIP: isolated identity; no system services, file associations or Shortcuts registration')
PY
# Coordinated folders can reattach Finder metadata on launch. Keep the executable local
# and leave access links with the sources/ZIP instead of weakening signature checks.
mv "$REVIEW_STAGE/METATRON Revisión.app" "$LOCAL_REVIEW_APP"
/usr/bin/xattr -dr com.apple.FinderInfo "$LOCAL_REVIEW_APP" 2>/dev/null || true
/usr/bin/xattr -dr com.apple.ResourceFork "$LOCAL_REVIEW_APP" 2>/dev/null || true
/usr/bin/xattr -d com.apple.FinderInfo "$LOCAL_REVIEW_APP" 2>/dev/null || true
/usr/bin/xattr -d com.apple.ResourceFork "$LOCAL_REVIEW_APP" 2>/dev/null || true
/usr/bin/codesign --verify --deep --strict "$LOCAL_REVIEW_APP"
mkdir -p "$LOCAL_REVIEW_DIR/Perfil"
ln -s "$LOCAL_REVIEW_APP" "$REVIEW_APP"
ln -s "$LOCAL_REVIEW_DIR/Perfil" "$REVIEW_DIR/Perfil"
python3 - "$ROOT_DIR" "$REVIEW_DIR" <<'PY'
from pathlib import Path
import hashlib,json,plistlib,subprocess,sys
root,out=map(Path,sys.argv[1:]); app=out/'METATRON Revisión.app'; info=plistlib.loads((app/'Contents/Info.plist').read_bytes())
record={'app_location':str(app.resolve()),'profile_directory':str(app.resolve().parent/'Perfil'),'base':'4b75e3ede27b20a490d59fa167d2afea58b8e25d','source_commit':subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip(),'version':info['CFBundleShortVersionString'],'build':info['CFBundleVersion'],'bundle_id':info['CFBundleIdentifier'],'signing':'ad hoc','profile':'Perfil beside the review app; isolated preferences keyed by canonical path','system_integrations':'services, file associations, login and App Intents registration disabled for review','binaries':{name:hashlib.sha256((app/'Contents/MacOS'/name).read_bytes()).hexdigest() for name in ('METATRON','metatron-cli')}}
(out/'PROVENANCE.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
(out/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256((out/name).read_bytes()).hexdigest()+'  '+name+'\n' for name in ('METATRON-candidata.zip','PROVENANCE.json')))
print(app)
PY
