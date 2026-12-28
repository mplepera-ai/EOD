"""Count hot reads inside the two forks, without timing these builds."""
from pathlib import Path
import re,sys,shutil
source,dest=map(Path,sys.argv[1:])
shutil.copytree(source,dest)
for path,methods in {'domain/humans/human_store':['read','snapshot'],'domain/spatial/spatial_store':['read','snapshot'],
        'events/event_ledger':['event'],'simulation/humans/sacred_focus':['evidence'],
        'simulation/humans/human_maintenance':['decide'],'ai/humans/utility_selector':['valid_trace']}.items():
    f=dest/(path+'.gd')
    text=f.read_text().replace('Dictionary: return _record','Dictionary:\n\treturn _record')
    for name in methods:
        k=path.split('/')[-1]+'_'+name
        m=re.search('^.*func '+name+r'\(.*\) -> \w+:',text,re.M)
        assert m,(path,name)
        text=text[:m.end()]+f'\n\tif Engine.has_meta("qa"):\n\t\tvar qa: Dictionary = Engine.get_meta("qa")\n\t\tqa["{k}"]=qa.get("{k}",0)+1'+text[m.end():]
    f.write_text(text)
