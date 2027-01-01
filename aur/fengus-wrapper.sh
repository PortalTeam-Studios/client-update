#!/bin/sh
MANAGED="${XDG_DATA_HOME:-$HOME/.local/share}/fengus/app/game.AppImage"
if [ -x "$MANAGED" ]; then
  TARGET="$MANAGED"
elif [ -x "$HOME/.local/share/fengus/app/game.AppImage" ]; then
  TARGET="$HOME/.local/share/fengus/app/game.AppImage"
else
  TARGET="/opt/fengus/game.AppImage"
fi
if [ ! -e /dev/fuse ]; then
  export APPIMAGE_EXTRACT_AND_RUN=1
fi
exec "$TARGET" "$@"
