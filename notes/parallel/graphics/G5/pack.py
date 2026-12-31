"""Embed the review gallery for offline use. Pass the output HTML path."""
import base64
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
source = (root / "gallery.html").read_text()
media = {}
for file in sorted(root.glob("*.png")):
    if file.stem not in ("review","skyline","hud"):
        media[file.stem] = "data:image/png;base64,"+base64.b64encode(file.read_bytes()).decode("ascii")
assert len(media)==27
source = source.replace(' src="stage-11.png"', '')
source = source.replace('const media = {};', 'const media = '+json.dumps(media)+';')
Path(sys.argv[1]).write_text(source)
