"""Instrument disposable sources only. Compare probe counters on exact engine paths."""
from pathlib import Path
import sys
import shutil

source, target = map(Path,sys.argv[1:])
shutil.copytree(source,target)
for name,signature,key in [
    ('persistence/snapshots/settlement_validation','static func valid(saved: Dictionary, events: Array) -> bool:', 'replay'),
    ('events/event_ledger','func snapshot() -> Dictionary:', 'history'),
    ('app/bootstrap/world_session','func snapshot() -> Dictionary:', 'full_state'),
    ('persistence/codecs/canonical_json','func encode(value: Variant) -> String:', 'encode')
]:
    f=target/(name+'.gd')
    text=f.read_text()
    assert text.count(signature)==1
    f.write_text(text.replace(signature,signature+f'\n\tEngine.set_meta("{key}",Engine.get_meta("{key}",0)+1)'))
