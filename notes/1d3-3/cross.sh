#!/bin/bash
: "${A:?Set a new scratch directory}" "${E:?Set the archived evidence directory}"
set -eu
mkdir -p "$A/crosscheck"
for row in "4 powers 20 10" "7 settlement 24 20" "8 drought 30 20" "8 drought 42 20";do
 set -- $row; n=$1;profile=$2;tick=$3;rain=$4
 root=$A/crosscheck/$profile$tick
 mkdir -p "$root"
 export HOME=$root XDG_DATA_HOME=$root/data XDG_CACHE_HOME=$root/cache XDG_CONFIG_HOME=$root/config
 case "$n" in
 4) rev=d44d8624b1fe76add592626ef09b6f63d56211e0;;
 7) rev=4123de1aaafd260b320aa798cf31a6a4a50eb83c;;
 8) rev=52c4d6c293b245b042431f1f51802f232ed473c6;;
 esac
 git archive "$rev" game|tar -xC "$root"
 run(){ local game=$1 script=$2;shift 2
 timeout 900 godot --headless --path "$game" --script "$E/probes/$script.gd" --quit-after 600 -- "$@" >"$root/$script.log" 2>&1
 if grep -Eq 'ERROR|WARNING|Assertion failed|FATAL|FAIL' "$root/$script.log";then tail -12 "$root/$script.log";exit 1;fi
 }
 run "$root/game" xsave_write "$profile" "$tick" old "$rain"
 run "$A/after/game" xsave_load old
 if [ "$tick" = 30 ];then run "$A/after/game" forged_save old;fi
 python3 - "$root" <<'PY'
import json,sys,pathlib
r=pathlib.Path(sys.argv[1])
def records(name,tag):
 lines=(r/(name+'.log')).read_text().splitlines()
 assert lines[-1].startswith(tag+' ')
 return [json.loads(l[3:]) for l in lines if l.startswith(tag+' ')]
a,=records("xsave_write","XW")
b,=records("xsave_load","XL")
assert a["ok"] and b["loaded"] and b["restored"] and a["continued"] and b["continued"]
assert a["digest_after_12"]==b["digest_after_12"]
print(r.name,a["digest_after_12"])
if (r/'forged_save.log').exists():
 cases=records("forged_save","FG")
 assert len(cases)==len(set(c["case"] for c in cases))==9 and [c["case"] for c in cases if c["loaded"]]==["control_unchanged"]
 print("FORGERY_OK controls=8 accepted=1")
PY
done
