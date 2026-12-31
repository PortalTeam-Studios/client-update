{ self }:
{ config, lib, pkgs, ... }:
let
  cfg = config.services.fengus;
in {
  options.services.fengus = {
    enable = lib.mkEnableOption "Fengus client";
    autoUpdate = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Periodically download the latest Fengus AppImage into ~/.local/share/fengus/app.";
    };
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      self.packages.${pkgs.system}.default
      self.packages.${pkgs.system}.fengus-update
    ];
    systemd.user.services.fengus-update = lib.mkIf cfg.autoUpdate {
      description = "Update Fengus client";
      serviceConfig.Type = "oneshot";
      serviceConfig.ExecStart = "${self.packages.${pkgs.system}.fengus-update}/bin/fengus-update";
    };
    systemd.user.timers.fengus-update = lib.mkIf cfg.autoUpdate {
      description = "Periodic Fengus client update";
      timerConfig = {
        OnBootSec = "5m";
        OnUnitActiveSec = "6h";
        Unit = "fengus-update.service";
      };
      wantedBy = [ "timers.target" ];
    };
  };
}
