{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.services.y3m;
in
{

  options.services.y3m = with lib; {

    enable = mkEnableOption ''
      y3m push-to-talk dictation hub, run as a systemd user service (`y3m daemon`)
    '';

    package = mkOption {
      type = types.package;
      default = inputs.y3m.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = literalExpression "inputs.y3m.packages.\${system}.default";
      description = "y3m package to install and run";
    };

    autoStart = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Start the daemon when the graphical session starts. When false the unit is
        still installed and can be started with `systemctl --user start y3m`.
      '';
    };

    target = mkOption {
      type = types.str;
      default = "graphical-session.target";
      description = "User target the daemon is started with and stopped with";
    };
  };

  config = lib.mkIf cfg.enable {

    environment.systemPackages = [ cfg.package ];

    systemd.user.services.y3m = {
      description = "y3m push-to-talk dictation hub";
      wantedBy = lib.optionals cfg.autoStart [ cfg.target ];
      partOf = [ cfg.target ];
      after = [
        cfg.target
        "pipewire.service"
        "wireplumber.service"
      ];
      # the y3m wrapper only suffixes PATH with its own tmux, so the user's tmux
      # (whose version must match the running tmux server) has to come first
      path = [
        "/run/wrappers"
        "/etc/profiles/per-user/%u"
        "/run/current-system/sw"
      ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} daemon";
        Restart = "on-failure";
        RestartSec = "3s";
      };
    };
  };
}
