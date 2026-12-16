#!/usr/bin/env bash
# Verify the actual ZIP outside Desktop/File Provider metadata, without launching UI.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZIP_PATH="${1:-$ROOT_DIR/dist/METATRON.zip}"
VERIFY_DIR="$(mktemp -d "${TMPDIR:-/tmp}/metatron-verify.XXXXXX")"
trap 'rm -rf "$VERIFY_DIR"' EXIT
/usr/bin/ditto -x -k "$ZIP_PATH" "$VERIFY_DIR"
APP_BUNDLE="$VERIFY_DIR/METATRON.app"
/usr/bin/codesign --verify --deep --strict "$APP_BUNDLE"
/usr/bin/codesign --verify --strict "$APP_BUNDLE/Contents/MacOS/metatron-cli"
/usr/bin/python3 - "$APP_BUNDLE" "$ROOT_DIR/Resources/Info.plist" <<'CHECK'
import json,plistlib,sys
from pathlib import Path
app=Path(sys.argv[1]);expected=plistlib.loads(Path(sys.argv[2]).read_bytes());info=plistlib.loads((app/'Contents/Info.plist').read_bytes())
for key in ('CFBundleIdentifier','CFBundleShortVersionString','CFBundleVersion','LSMinimumSystemVersion','LSMultipleInstancesProhibited'):
    if info.get(key)!=expected.get(key):raise SystemExit('Package metadata mismatch: '+key)
for name in ('AppIcon.icns','LICENSE','HelpContent/es.json','HelpContent/en.json','HelpContent/demostracion.csv'):
    if not (app/'Contents/Resources'/name).is_file():raise SystemExit('Missing resource: '+name)
for code in ('es', 'en'):
    book=json.loads((app/'Contents/Resources/HelpContent'/ (code+'.json')).read_text())
    if book.get('language') != code or len(book.get('articles', [])) < 21:
        raise SystemExit('Incomplete help resource: '+code)
metadata=app/'Contents/Resources/Metadata.appintents/extract.actionsdata'
if not metadata.is_file():raise SystemExit('Missing extracted App Intents metadata')
actions=json.loads(metadata.read_text()).get('actions',{})
for action in ('OpenMetatronIntent','PrepareFilesIntent','RunRecipeIntent'):
    if action not in actions:raise SystemExit('Missing App Intent: '+action)
print('METATRON '+info['CFBundleShortVersionString']+' build '+info['CFBundleVersion']+'; metadata and three App Intents verified')
CHECK
HOST_ARCH="$(uname -m)"
for executable in METATRON metatron-cli; do
  /usr/bin/lipo "$APP_BUNDLE/Contents/MacOS/$executable" -verify_arch "$HOST_ARCH"
done
# Test a real conversion from the distributed CLI; originals must remain unchanged.
mkdir "$VERIFY_DIR/input" "$VERIFY_DIR/output"
printf 'Nombre,Estado\nMuestra,Listo\n' > "$VERIFY_DIR/input/sample.csv"
"$APP_BUNDLE/Contents/MacOS/metatron-cli" convert "$VERIFY_DIR/input/sample.csv" --to md -o "$VERIFY_DIR/output" >/dev/null
/usr/bin/python3 - "$VERIFY_DIR" <<'CHECK'
import hashlib,json,sys
from urllib.parse import urlparse,unquote
from pathlib import Path
root=Path(sys.argv[1]);outputs=list((root/'output').glob('*.md'));receipts=list((root/'output').glob('metatron-*.json'))
if len(outputs)!=1 or len(receipts)!=1:raise SystemExit('CLI did not publish Markdown and receipt')
if 'Muestra' not in outputs[0].read_text():raise SystemExit('Markdown lost fixture content')
if (root/'input/sample.csv').read_bytes()!=b'Nombre,Estado\nMuestra,Listo\n':raise SystemExit('CLI modified its input')
files=json.loads(receipts[0].read_text())
if not files:raise SystemExit('Empty receipt')
for item in files:
    path=Path(unquote(urlparse(item['url']).path))
    if hashlib.sha256(path.read_bytes()).hexdigest()!=item['digest']:raise SystemExit('Receipt hash mismatch')
print('Distributed CLI: CSV to Markdown; input preserved; receipt generated')
CHECK
# Regressions introduced in 2.3.2 must run through the distributed executable too.
/usr/bin/python3 - "$APP_BUNDLE/Contents/MacOS/metatron-cli" "$ROOT_DIR/Tests/Fixtures/Spreadsheet/order-hidden-unicode.xlsx" "$VERIFY_DIR" <<'CHECK'
import hashlib,math,struct,subprocess,sys,unicodedata,wave
from pathlib import Path
cli,book,root=Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[3])
original=hashlib.sha256(book.read_bytes()).hexdigest()
excel=root/'excel';excel.mkdir()
p=subprocess.run([str(cli),'convert',str(book),'--to','csv','--sheets','all','-o',str(excel)],capture_output=True,text=True,check=True)
files=list(excel.glob('*.csv'))
if len(files)!=3 or not all(any(name in unicodedata.normalize('NFC',f.name) for f in files) for name in ['Oculta','Detalle ñ','Resumen']):raise SystemExit('Distributed XLSX selection lost a sheet or its identity')
if '3 de 3' not in p.stderr:raise SystemExit('Distributed XLSX selection did not report its scope')
if hashlib.sha256(book.read_bytes()).hexdigest()!=original:raise SystemExit('Distributed XLSX conversion modified its source')
source=root/'low-rate.wav'
with wave.open(str(source),'wb') as w:
    w.setparams((2,2,16000,0,'NONE','not compressed'))
    w.writeframes(b''.join(struct.pack('<hh',int(8000*math.sin(i*2*math.pi*440/16000)),int(8000*math.sin(i*2*math.pi*440/16000))) for i in range(32000)))
before=hashlib.sha256(source.read_bytes()).hexdigest()
encoded=root/'encoded';decoded=root/'decoded'
subprocess.run([str(cli),'convert',str(source),'--to','m4a','-o',str(encoded)],check=True,stdout=subprocess.DEVNULL)
audio=next(encoded.glob('*.m4a'))
subprocess.run([str(cli),'convert',str(audio),'--to','wav','-o',str(decoded)],check=True,stdout=subprocess.DEVNULL)
# Core Audio can emit WAVE_FORMAT_EXTENSIBLE, unsupported by older Python wave readers.
data=next(decoded.glob('*.wav')).read_bytes()
if data[:4]!=b'RIFF' or data[8:12]!=b'WAVE':raise SystemExit('Decoded output is not RIFF/WAVE')
chunks={};offset=12
while offset+8<=len(data):
    name=data[offset:offset+4];size=struct.unpack_from('<I',data,offset+4)[0]
    chunks[name]=data[offset+8:offset+8+size];offset+=8+size+(size%2)
fmt=chunks.get(b'fmt ',b'');payload=chunks.get(b'data',b'')
if len(fmt)<16:raise SystemExit('Missing WAV format')
code,channels,rate,_,align,bits=struct.unpack_from('<HHIIHH',fmt)
if code==65534:
    if len(fmt)<40 or fmt[24:40]!=bytes.fromhex('0100000000001000800000aa00389b71'):raise SystemExit('Unexpected extensible WAV subtype')
elif code!=1:raise SystemExit('Unexpected WAV codec')
if channels!=2 or bits!=16 or align!=4 or rate<=0 or abs(len(payload)/align/rate-2)>0.1:raise SystemExit('Distributed audio lost duration or channels')
if not any(payload):raise SystemExit('Distributed audio is unexpectedly silent')
if hashlib.sha256(source.read_bytes()).hexdigest()!=before:raise SystemExit('Distributed audio modified its source')
print('Distributed CLI: all XLSX sheets, scope warning, and 16 kHz audio round trip verified')
CHECK
# Watch startup must fail, rather than hang, for unavailable inputs.
if "$APP_BUNDLE/Contents/MacOS/metatron-cli" watch "$VERIFY_DIR/missing" --to jpg >/dev/null 2>&1; then
  echo 'CLI accepted a missing watch folder' >&2; exit 1
fi
# A terminal interrupt must cancel the watcher rather than abandon it.
/usr/bin/python3 - "$APP_BUNDLE/Contents/MacOS/metatron-cli" "$VERIFY_DIR/input" <<'CHECK'
import select,signal,subprocess,sys,time
from pathlib import Path
folder=Path(sys.argv[2]);destination=folder.parent/'watch-output'
p=subprocess.Popen([sys.argv[1],'watch',str(folder),'--to','md','-o',str(destination)],stdout=subprocess.PIPE,stderr=subprocess.PIPE)
try:
    if not select.select([p.stdout],[],[],5)[0]:raise SystemExit('Watcher did not become ready')
    if not p.stdout.readline().startswith(b'Vigilando'):raise SystemExit('Watcher startup failed')
    source=folder/'watched.csv';source.write_text('Nombre,Estado\nAutomatizado,Listo\n')
    limit=time.monotonic()+10
    while time.monotonic()<limit and not list(destination.glob('*.md')):time.sleep(0.05)
    result=list(destination.glob('*.md'))
    if len(result)!=1 or 'Automatizado' not in result[0].read_text():raise SystemExit('Distributed watcher did not convert its arrival')
    p.send_signal(signal.SIGINT)
    _,err=p.communicate(timeout=5)
    if p.returncode!=130:raise SystemExit('CLI interrupt failed: '+str(p.returncode)+' '+err.decode())
finally:
    if p.poll() is None:p.kill();p.wait()
print('Distributed CLI: watched CSV converted; Ctrl+C stopped intake cleanly')
CHECK
if [[ "${METATRON_REQUIRE_TEAM_ID:-0}" == 1 ]]; then
  DETAILS="$(/usr/bin/codesign -d --verbose=4 "$APP_BUNDLE" 2>&1)"
  if ! /usr/bin/grep -Eq '^TeamIdentifier=[A-Z0-9]{10}$' <<< "$DETAILS"; then
    echo 'Apple signing identity/Team ID required for native Shortcuts validation' >&2; exit 1
  fi
fi
/usr/bin/shasum -a 256 "$ZIP_PATH"
echo 'Package verification passed'
