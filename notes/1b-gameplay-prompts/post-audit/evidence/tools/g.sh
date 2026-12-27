#!/bin/bash
# g.sh <scratch-rev> <script res path> [args...]  -- isolated headless run with timeout
rev=$1; shift; script=$1; shift
d=${GH:-$(mktemp -d /tmp/gh.XXXX)}
XDG_DATA_HOME=$d/data XDG_CONFIG_HOME=$d/config XDG_CACHE_HOME=$d/cache HOME=$d timeout ${TO:-600} /home/claude/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path /home/claude/audit19/scratch/$rev/game --script $script "$@" 2>&1
echo "EXIT=$?"
