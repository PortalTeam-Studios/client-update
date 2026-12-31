#!/usr/bin/env bash
set -euo pipefail
VERSION="${1:?version}"
APPIMAGE="${2:?game.AppImage}"
OUTDIR="${3:?outdir}"
HERE="$(cd -- "$(dirname -- "$0")/.." && pwd)"
WORK="${WORK_DIR:-/tmp/opencode/client-update-build}"
rm -rf "$WORK"
mkdir -p "$WORK/deb/root/opt/fengus" "$WORK/deb/root/usr/bin" \
  "$WORK/deb/root/usr/share/applications" \
  "$WORK/deb/root/usr/share/icons/hicolor/256x256/apps" \
  "$WORK/deb/root/usr/share/pixmaps" "$WORK/deb/ctl" "$OUTDIR"

install -m 755 "$APPIMAGE" "$WORK/deb/root/opt/fengus/game.AppImage"
install -m 755 "$HERE/packaging/linux/fengus-wrapper.sh" "$WORK/deb/root/usr/bin/fengus"
install -m 644 "$HERE/packaging/linux/fengus.desktop" \
  "$WORK/deb/root/usr/share/applications/com.portalteam.fengus.launcher.desktop"
install -m 644 "$HERE/packaging/linux/icon.png" \
  "$WORK/deb/root/usr/share/icons/hicolor/256x256/apps/fengus.png"
install -m 644 "$HERE/packaging/linux/icon.png" "$WORK/deb/root/usr/share/pixmaps/fengus.png"
cat > "$WORK/deb/ctl/control" <<CTL
Package: fengus
Version: $VERSION
Architecture: amd64
Maintainer: PortalTeam Studios <noreply@portalteam.invalid>
Installed-Size: $(du -sk "$WORK/deb/root" | cut -f1)
Section: games
Priority: optional
Recommends: ca-certificates, xdg-utils
Description: Fengus client launcher with automatic updates
 Fengus launcher bundle. Game files are not included; place the
 Minecraft PE 0.15.10 files in ~/.local/share/mcpelauncher/gamedir.
CTL
cat > "$WORK/deb/ctl/postinst" <<'PST'
#!/bin/sh
set -e
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
exit 0
PST
chmod 755 "$WORK/deb/ctl/postinst"
printf '2.0\n' > "$WORK/deb/debian-binary"
tar --owner=0 --group=0 --numeric-owner -czf "$WORK/deb/control.tar.gz" -C "$WORK/deb/ctl" .
tar --owner=0 --group=0 --numeric-owner -cJf "$WORK/deb/data.tar.xz" -C "$WORK/deb/root" .
DEB="$OUTDIR/game.deb"
rm -f "$DEB"
( cd "$WORK/deb" && ar rc "$DEB" debian-binary control.tar.gz data.tar.xz )

# RPM
mkdir -p "$WORK/rpm"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
install -m 755 "$APPIMAGE" "$WORK/rpm/SOURCES/game.AppImage"
install -m 755 "$HERE/packaging/linux/fengus-wrapper.sh" "$WORK/rpm/SOURCES/fengus"
install -m 644 "$HERE/packaging/linux/fengus.desktop" "$WORK/rpm/SOURCES/fengus.desktop"
install -m 644 "$HERE/packaging/linux/icon.png" "$WORK/rpm/SOURCES/fengus.png"
cat > "$WORK/rpm/SPECS/fengus.spec" <<SPEC
%global __os_install_post %{nil}
%global debug_package %{nil}
Name: fengus
Version: $VERSION
Release: 1
Summary: Fengus client launcher with automatic updates
License: Proprietary
BuildArch: x86_64
Source0: game.AppImage
Source1: fengus
Source2: fengus.desktop
Source3: fengus.png

%description
Fengus launcher bundle. Game files are not included; place the
Minecraft PE 0.15.10 files in ~/.local/share/mcpelauncher/gamedir.

%install
mkdir -p %{buildroot}/opt/fengus %{buildroot}/usr/bin %{buildroot}/usr/share/applications %{buildroot}/usr/share/icons/hicolor/256x256/apps
install -m 755 %{_sourcedir}/game.AppImage %{buildroot}/opt/fengus/game.AppImage
install -m 755 %{_sourcedir}/fengus %{buildroot}/usr/bin/fengus
install -m 644 %{_sourcedir}/fengus.desktop %{buildroot}/usr/share/applications/com.portalteam.fengus.launcher.desktop
install -m 644 %{_sourcedir}/fengus.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/fengus.png

%files
/opt/fengus/game.AppImage
/usr/bin/fengus
/usr/share/applications/com.portalteam.fengus.launcher.desktop
/usr/share/icons/hicolor/256x256/apps/fengus.png
SPEC
rpmbuild --define "_topdir $WORK/rpm" -bb "$WORK/rpm/SPECS/fengus.spec" > "$WORK/rpmbuild.log" 2>&1
RPM=$(find "$WORK/rpm/RPMS" -name '*.rpm' | head -1)
cp "$RPM" "$OUTDIR/game.rpm"
ls -l "$OUTDIR/game.deb" "$OUTDIR/game.rpm"
sha256sum "$OUTDIR/game.deb" "$OUTDIR/game.rpm"
