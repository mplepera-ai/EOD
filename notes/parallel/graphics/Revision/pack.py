"""Embed the gallery's local WebP files in one offline review copy."""
import base64
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
text = (root/"gallery.html").read_text(encoding="utf-8")
marker = "{} // OFFLINE"
assert text.count(marker) == 1
images = {}
for path in sorted((root/"views").glob("*.webp")):
    data = path.read_bytes()
    assert data[:4] == b"RIFF" and data[8:12] == b"WEBP"
    images[path.stem] = "data:image/webp;base64," + base64.b64encode(data).decode("ascii")
assert len(images) == 93
output = Path(sys.argv[1])
output.write_text(text.replace(marker, json.dumps(images, separators=(",", ":"))), encoding="utf-8")
print(output.name, len(images), "images", output.stat().st_size, "bytes")
