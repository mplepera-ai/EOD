"""Bundle compare.html and its local media for offline review."""
from base64 import b64encode
from pathlib import Path
import sys

here = Path(__file__).resolve().parent
html = (here / 'compare.html').read_text()
for media in [*(here.glob('*-wide.png')), *(here.glob('*-close.png')), here/'village.mp4']:
    mime = 'image/png' if media.suffix=='.png' else 'video/mp4'
    url = 'data:'+mime+';base64,'+b64encode(media.read_bytes()).decode('ascii')
    assert media.name in html
    html = html.replace(media.name,url)
assert html.count('data:image/png;base64,')==8
assert html.count('data:video/mp4;base64,')==1
Path(sys.argv[1]).write_text(html)
