# Fengus client updates

Release artifacts and update feed for the Fengus client (Windows, Linux, Android).

## Layout

- `latest.json` — update feed read by every client on startup.
- `VERSION` — current client version.
- `docs/` — GitHub Pages content (`https://portalteam-studios.github.io/client-update/`):
  - `apt/` — APT repository (stable/main, amd64)
  - `rpm/` — DNF/YUM repository (x86_64)
- `LICENSE` — Fengus proprietary license notice (also installed by AUR package)
- `aur/PKGBUILD`, `aur/.SRCINFO` — AUR package `fengus`
- `flake.nix`, `packaging/nix/` — Nix flake + NixOS module
- `packaging/linux/` — AppImage wrapper helpers and desktop entry
- `scripts/build_linux_packages.sh` — builds `game.deb` + `game.rpm` from `game.AppImage`
- `scripts/publish_repo.py` — regenerates `latest.json`, AUR files, Nix hash, APT/DNF metadata

## Release assets

Every release tag `v<version>` on GitHub Releases carries:

| asset | platform |
|---|---|
| `Fengus-Windows-x86-Setup.exe` | Windows x86 installer (launcher + game files) |
| `Fengus-Linux-x86_64.AppImage` | Linux x86_64 AppImage |
| `Fengus-Debian-Ubuntu-x86_64.deb` | Debian/Ubuntu x86_64 package |
| `Fengus-Fedora-RHEL-x86_64.rpm` | Fedora/RHEL x86_64 package |
| `Fengus-Android.apk` | Android release APK |

Full release packages include the game files (`gamedir`). The launcher also supports
a game-less layout and shows "Game files missing" until `gamedir` is supplied.

## Auto update

`latest.json` format:

```json
{
  "version": "1.0.22",
  "androidVersionCode": 100022,
  "assets": {
    "windows":  {"file": "Fengus-Windows-x86-Setup.exe", "url": "...", "sha256": "...", "size": 0},
    "appimage": {"file": "Fengus-Linux-x86_64.AppImage", "url": "...", "sha256": "...", "size": 0},
    "deb":      {"file": "Fengus-Debian-Ubuntu-x86_64.deb", "url": "...", "sha256": "...", "size": 0},
    "rpm":      {"file": "Fengus-Fedora-RHEL-x86_64.rpm", "url": "...", "sha256": "...", "size": 0},
    "apk":      {"file": "Fengus-Android.apk", "url": "...", "sha256": "...", "size": 0}
  }
}
```

Clients fetch
`https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/latest.json`
(or `FENGUS_UPDATE_URL` override), compare versions, download the asset for their
platform with progress shown in the UI, verify SHA-256, install and restart.

- Windows: downloads the setup installer, copies the running launcher to
  `update/update-helper.exe`, and runs it with
  `--fengus-apply-update <pid> <path> --installer <setup.exe>`; the helper waits for
  the old process to exit, runs `setup.exe /S /D=<dir>`, then starts the new app.
- Linux: downloads `game.AppImage`; replaces `$APPIMAGE` when writable, otherwise
  `~/.local/share/fengus/app/game.AppImage`, then `execv`s it. `.deb`, `.rpm`, AUR and
  Nix wrappers prefer the managed user AppImage over the installed copy.
- Android: downloads `game.apk` into `files/updates/`, verifies SHA-256, opens the
  in-app `PackageInstaller` session (requests unknown-sources permission if needed).

## Linux repositories

APT (`/etc/apt/sources.list.d/fengus.list`):

```
deb [trusted=yes] https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/docs/apt stable main
```

DNF/YUM (`/etc/yum.repos.d/fengus.repo`):

```
[fengus]
name=Fengus
baseurl=https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/docs/rpm
enabled=1
gpgcheck=0
```

AUR: build `aur/PKGBUILD` with `makepkg -si` (package `fengus`).

NixOS flake:

```nix
{
  inputs.fengus.url = "github:PortalTeam-Studios/client-update";
  # NixOS configuration:
  imports = [ inputs.fengus.nixosModules.default ];
  services.fengus.enable = true;      # installs fengus + fengus-update timer
  # or: nix run github:PortalTeam-Studios/client-update
}
```

## Publishing a new build

1. Build release artifacts into a dist directory (`game.exe`, `game.AppImage`,
   `game.deb`, `game.rpm`, `game.apk`) — all with release flags, logging disabled.
2. Update `VERSION` and run:

   ```bash
   python3 scripts/publish_repo.py --version X.Y.Z --dist /path/to/dist --repo .
   ```

   This rewrites `latest.json`, AUR `PKGBUILD`/`.SRCINFO`, `packaging/nix/release.nix`
   and `docs/apt` + `docs/rpm` metadata.

3. Commit + tag + push, then publish the GitHub Release with all five assets:

   ```bash
   git add -A && git commit -m "release X.Y.Z"
   git tag vX.Y.Z && git push origin HEAD:main --tags
   gh release create vX.Y.Z game.exe game.AppImage game.deb game.rpm game.apk \
      --repo PortalTeam-Studios/client-update --title "Fengus X.Y.Z"
   ```

Clients on older versions pick the new release up on next launch.
