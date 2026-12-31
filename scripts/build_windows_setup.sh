#!/usr/bin/env bash
set -euo pipefail
VERSION="${1:?version}"
LAUNCHER="${2:?game.exe}"
HOST="${3:?fengus-host.exe}"
ASSETS="${4:?launcher assets dir}"
FMOD="${5:?fmod.dll}"
GAMEDIR="${6:?gamedir}"
OUTDIR="${7:?outdir}"
HERE="$(cd -- "$(dirname -- "$0")/.." && pwd)"
WORK="${WORK_DIR:-/tmp/opencode/client-update-winbuild}"
rm -rf "$WORK"
mkdir -p "$WORK/Fengus" "$OUTDIR"
install -m 755 "$LAUNCHER" "$WORK/Fengus/game.exe"
install -m 755 "$HOST" "$WORK/Fengus/fengus-host.exe"
cp -a "$ASSETS" "$WORK/Fengus/assets"
rm -f "$WORK/Fengus/assets/fengus_icon.o" "$WORK/Fengus/assets/fengus_icon_win.o"
install -m 644 "$FMOD" "$WORK/Fengus/fmod.dll"
cp -a "$GAMEDIR" "$WORK/Fengus/gamedir"
cat > "$WORK/Fengus/README.txt" <<'RM'
Fengus for Windows (x86)
=========================
Run game.exe to start the launcher.

Requirements: 64-bit Windows 10/11 with OpenGL 2.1+ drivers.
Game files are not included. Place the Minecraft PE 0.15.10 game files in
the gamedir folder next to game.exe (gamedir\lib\x86\libminecraftpe.so and
gamedir\assets). Fengus starts and works as soon as those files are present.

Fengus is proprietary software. Copyright (c) 2026 PortalTeam Studios.
All rights reserved. Unauthorized copying, modification, reverse engineering,
or redistribution is prohibited.
RM
cat > "$WORK/Fengus/LEGAL.txt" <<'LG'
Fengus is proprietary software.
Copyright (c) 2026 PortalTeam Studios. All rights reserved.

Unauthorized copying, modification, reverse engineering, decompilation, or
redistribution of the Fengus binaries, assets, or services, in whole or in
part, is prohibited.

Third-party components remain under their respective licenses.
LG
cp "$HERE/packaging/windows/fengus.nsi" "$WORK/fengus.nsi"
( cd "$WORK" && makensis -DVERSION="$VERSION" fengus.nsi > "$WORK/makensis.log" 2>&1 )
cp "$WORK/Fengus-Windows-x86-Setup.exe" "$OUTDIR/Fengus-Windows-x86-Setup.exe"
ls -l "$OUTDIR/Fengus-Windows-x86-Setup.exe"
sha256sum "$OUTDIR/Fengus-Windows-x86-Setup.exe"
