"""Enregistre une capture PNG de l’émulateur Android actuellement affiché."""
import os
import sys
import subprocess
from pathlib import Path

adb = Path(os.environ['LOCALAPPDATA']) / 'Android/sdk/platform-tools/adb.exe'
out = Path(__file__).resolve().parent / 'captures' / (sys.argv[1] + '.png')
out.parent.mkdir(exist_ok=True)
out.write_bytes(subprocess.check_output([str(adb), '-s', 'emulator-5554', 'exec-out', 'screencap', '-p']))
