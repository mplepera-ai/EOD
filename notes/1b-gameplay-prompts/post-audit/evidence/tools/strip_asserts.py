"""Simulate a release export: GDScript removes assert(...) statements entirely,
so their arguments are never evaluated. Rewrites production scripts only."""
import pathlib, re, sys
root = pathlib.Path(sys.argv[1])
changed = []
for p in root.rglob("*.gd"):
    rel = p.relative_to(root).as_posix()
    if rel.startswith(("tests/", "audit/", "performance/")) or "/test_" in rel or rel.endswith("_capture.gd"): continue
    s = p.read_text()
    out, i, n = [], 0, 0
    while True:
        m = re.search(r"\bassert\(", s[i:])
        if not m: out.append(s[i:]); break
        a = i + m.start(); out.append(s[i:a])
        j, depth = a + len("assert("), 1
        while depth:
            c = s[j]
            if c == "(": depth += 1
            elif c == ")": depth -= 1
            j += 1
        out.append("pass")
        n += 1; i = j
    if n:
        p.write_text("".join(out)); changed.append((rel, n))
for rel, n in changed: print(f"stripped {n:2d} assert(s) in {rel}")
