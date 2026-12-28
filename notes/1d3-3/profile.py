"""Add inclusive microsecond timers only to disposable source copies."""
from pathlib import Path
import sys,shutil,re
src,out=map(Path,sys.argv[1:])
shutil.copytree(src,out)
for path,names in {
 'persistence/save_service':'_read _write_buffer _replace make_envelope save_snapshot load_slot validate _read_bytes _readback _verified_copy',
 'persistence/snapshots/settlement_validation':'valid',
 'persistence/snapshots/validation':'valid_snapshot',
 'persistence/codecs/canonical_json':'encode decode',
 'persistence/codecs/continuous_storage':'pack unpack',
 'app/bootstrap/world_session':'snapshot restore_candidate _install_verified',
 'app/gameplay/gameplay_shell':'refresh',
 'preview/sacred_focus':'_sync',
}.items():
 f=out/(path+'.gd')
 text=f.read_text()
 for name in names.split():
    match=re.search(r'^(?:static )?func '+name+r'\(([^)]*)\) -> (\w+):$',text,re.M)
    if not match:
        assert name in ('_install_verified','_readback','_read_bytes','_verified_copy'),name
        continue
    args=','.join(a.split(':')[0].strip() for a in match[1].split(',') if a.strip())
    sig=match[0]
    call=f'_qa_{name}({args})'
    if match[2]!='void':call='var qa_result: Variant = '+call
    code=f'{sig}\n\tvar qa_start := Time.get_ticks_usec()\n\t{call}\n\tprint("P {name} ", Time.get_ticks_usec()-qa_start)\n'
    if match[2]!='void':code+='\treturn qa_result\n'
    text=text.replace(sig,code+'\n'+sig.replace('func '+name,'func _qa_'+name))
 if path.endswith('save_service'):
    for key,statement in [('flush','file.flush()'),('write','var written := file.store_buffer(bytes)'),('read','var bytes := file.get_buffer(length)')]:
        assert statement in text
        text=text.replace(statement,f'var qa_{key} := Time.get_ticks_usec()\n\t{statement}\n\tprint("P {key} ",Time.get_ticks_usec()-qa_{key})')
 f.write_text(text)
