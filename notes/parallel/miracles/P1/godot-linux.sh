#!/bin/bash
set -eu
if [[ -n ${APPDATA:-} ]]; then
  export HOME="$APPDATA" XDG_DATA_HOME="$APPDATA/data" XDG_CACHE_HOME="$LOCALAPPDATA/cache" XDG_CONFIG_HOME="$APPDATA/config"
fi
exec "${GODOT:-godot}" --audio-driver Dummy "$@"
