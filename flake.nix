{
  description = "Fengus client launcher and automatic updates";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
      rel = import ./packaging/nix/release.nix;
    in {
      packages = forAll (pkgs:
        let
          appimage = pkgs.fetchurl {
            url = rel.appimageUrl;
            hash = rel.appimageHash;
          };
          wrapped = pkgs.appimageTools.wrapType2 {
            pname = "fengus-appimage";
            version = rel.version;
            src = appimage;
          };
          launcher = pkgs.writeShellApplication {
            name = "fengus";
            runtimeInputs = [ pkgs.coreutils ];
            text = ''
              M="$HOME/.local/share/fengus/app/game.AppImage"
              if [ -x "$M" ]; then
                [ -e /dev/fuse ] || export APPIMAGE_EXTRACT_AND_RUN=1
                exec "$M" "$@"
              fi
              exec ${wrapped}/bin/fengus "$@"
            '';
          };
          updater = pkgs.writeShellApplication {
            name = "fengus-update";
            runtimeInputs = [ pkgs.curl pkgs.jq pkgs.coreutils ];
            text = ''
              set -euo pipefail
              URL="https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/latest.json"
              JSON="$(curl -fsSL "$URL")"
              APPURL="$(printf '%s' "$JSON" | jq -r '.assets.appimage.url // empty')"
              SHA="$(printf '%s' "$JSON" | jq -r '.assets.appimage.sha256 // empty')"
              VER="$(printf '%s' "$JSON" | jq -r '.version // empty')"
              [ -n "$APPURL" ] || exit 0
              DIR="$HOME/.local/share/fengus/app"
              mkdir -p "$DIR"
              if [ -f "$DIR/version" ] && [ "$(cat "$DIR/version")" = "$VER" ] && [ -x "$DIR/game.AppImage" ]; then
                exit 0
              fi
              TMP="$DIR/game.AppImage.new"
              curl -fsSL -o "$TMP" "$APPURL"
              if [ -n "$SHA" ]; then
                echo "$SHA  $TMP" | sha256sum -c -
              fi
              chmod 755 "$TMP"
              mv -f "$TMP" "$DIR/game.AppImage"
              printf '%s\n' "$VER" > "$DIR/version"
            '';
          };
        in {
          default = launcher;
          fengus = launcher;
          fengus-update = updater;
        });
      apps = forAll (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.system}.default}/bin/fengus";
        };
      });
      nixosModules.default = import ./packaging/nix/module.nix { inherit self; };
    };
}
