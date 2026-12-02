#!/usr/bin/env python3
"""Generate missing Flutter platform scaffolding without overwriting module code."""
import pathlib
import shutil
import subprocess
import tempfile

root = pathlib.Path(__file__).resolve().parent
flutter = shutil.which('flutter')
if not flutter:
    raise SystemExit('Flutter SDK not found on PATH. Install Flutter and run flutter doctor.')

with tempfile.TemporaryDirectory() as tmp:
    project = pathlib.Path(tmp) / 'smart_campus_member2'
    subprocess.run(
        [
            flutter,
            'create',
            '--no-pub',
            '--platforms=android,ios,web',
            '--project-name=smart_campus_member2',
            str(project),
        ],
        check=True,
    )
    for name in ('android', 'ios', 'web', '.metadata', '.gitignore'):
        src, dst = project / name, root / name
        if dst.exists():
            continue
        if src.is_dir():
            shutil.copytree(src, dst)
        elif src.is_file():
            shutil.copy2(src, dst)

manifest = root / 'android/app/src/main/AndroidManifest.xml'
if manifest.exists():
    content = manifest.read_text(encoding='utf-8')
    if 'android.permission.INTERNET' not in content:
        end = content.index('>') + 1
        content = (
            content[:end]
            + '\n    <uses-permission android:name="android.permission.INTERNET" />'
            + content[end:]
        )
        manifest.write_text(content, encoding='utf-8')

subprocess.run([flutter, 'pub', 'get'], cwd=root, check=True)
print('Ready. Run flutter analyze, flutter test, then flutter run -d chrome.')
