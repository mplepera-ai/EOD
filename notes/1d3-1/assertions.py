"""Reject side effects inside production assertions, including nested calls."""
from pathlib import Path
import re

# Ignore comments and literals. Any call beyond the existing pure queries
# needs inspection before it can be used in an assertion.
token = re.compile(r'''(?s:""".*?"""|\x27{3}.*?\x27{3}|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")|\#[^\n]*|\w+|[()]''')

def unsafe(text):
    words=[m.group() for m in token.finditer(text) if not m.group().startswith("#")]
    depth=0
    for i,word in enumerate(words):
        if word=="(":
            prev=words[i-1] if i else ""
            if not depth and prev!="assert":
                continue
            if depth and prev.isidentifier() and prev not in {"not","or","and","in","is_empty","valid_snapshot"}:
                return True
            depth+=1
        elif word==")" and depth:
            depth-=1
    return depth!=0

assert unsafe("if ready: assert (s.awaken())")
assert unsafe("assert((ok and\n island.register_site({})))")
assert unsafe("assert(s.cast_power(x))")
assert unsafe('assert(a, helper(")"))')
assert not unsafe('# assert(write())\nassert(not a.is_empty(), "call()")')
paths=[p for p in Path("game").rglob("*.gd") if "tests" not in p.parts and ".godot" not in p.parts
       and p.name!="capture.gd" and not p.name.startswith("test_") and not p.name.endswith("_capture.gd")]
bad=[p for p in paths if unsafe(p.read_text())]
assert paths and not bad,bad
print("ASSERTIONS_OK",len(paths),"scripts")
