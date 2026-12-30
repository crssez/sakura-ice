from pathlib import Path
import hashlib, json, sys
root = Path(__file__).resolve().parent
manifest = json.loads((root / 'manifest.json').read_text())
errors = []
for row in manifest['files']:
    p = root / row['path']
    if not p.is_file():
        errors.append('Missing: ' + row['path']); continue
    if p.stat().st_size != row['bytes'] or hashlib.sha256(p.read_bytes()).hexdigest() != row['sha256']:
        errors.append('Mismatch: ' + row['path'])
print('Checked', len(manifest['files']), 'files')
if errors:
    print('\n'.join(errors)); sys.exit(1)
print('PASS: all sizes and SHA-256 values match.')
