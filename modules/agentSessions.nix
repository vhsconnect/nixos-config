{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.agent-sessions-save;
  save = "-${lib.getExe cfg.package} save";
in
{

  options.services.agent-sessions-save = with lib; {

    enable = mkEnableOption ''
      saving the running claude code sessions (`agent-sessions save`) before
      shutdown, reboot and hibernate, so `agent-sessions restore` can bring them back
    '';

    user = mkOption {
      type = types.str;
      description = "User whose claude sessions are saved";
    };

    uid = mkOption {
      type = types.int;
      default =
        let
          declared = config.users.users.${cfg.user}.uid;
        in
        if declared != null then declared else 1000;
      defaultText = literalExpression "config.users.users.\${cfg.user}.uid, or 1000 when it is not declared";
      description = "uid of `user`, used to order the shutdown save before `user@<uid>.service` stops";
    };

    package = mkOption {
      type = types.package;
      default = import ../homemanager/scripts/agent-sessions.nix { inherit pkgs; };
      defaultText = literalExpression "import ../homemanager/scripts/agent-sessions.nix { inherit pkgs; }";
      description = "agent-sessions package providing the `save` subcommand";
    };

    sleepTargets = mkOption {
      type = types.listOf types.str;
      default = [
        "hibernate"
        "hybrid-sleep"
        "suspend-then-hibernate"
      ];
      description = ''
        Sleep modes to save sessions before, each `<mode>.target` with its
        `systemd-<mode>.service`. Add "suspend" to also save on plain suspend.
      '';
    };

    batteryThreshold = mkOption {
      type = types.nullOr (types.ints.between 0 100);
      default = 3;
      description = ''
        Save when a discharging battery reports this percentage or less, before it
        dies and takes the sessions with it, checked once a minute. null disables it.
      '';
    };
  };

  config = lib.mkIf cfg.enable {

    # Stop order is the reverse of start order, so a unit ordered Before= the
    # save stops after it. The tmux server lives in the login session-N.scope
    # and the panes under user@<uid>.service; both must outlive ExecStop.
    systemd.units."session-.scope" = {
      overrideStrategy = "asDropin";
      text = ''
        [Unit]
        Before=agent-sessions-save-shutdown.service
      '';
    };

    systemd.services.agent-sessions-save-shutdown = {
      description = "Save claude code sessions before shutdown";
      wantedBy = [ "multi-user.target" ];
      after = [ "user@${toString cfg.uid}.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = cfg.user;
        ExecStart = "${pkgs.coreutils}/bin/true";
        ExecStop = save;
      };
    };

    systemd.services.agent-sessions-save = {
      description = "Save claude code sessions";
      wantedBy = map (t: "${t}.target") cfg.sleepTargets;
      before = map (t: "systemd-${t}.service") cfg.sleepTargets;
      serviceConfig = {
        Type = "oneshot";
        User = cfg.user;
        ExecStart = save;
      };
    };

    systemd.services.agent-sessions-battery-check = lib.mkIf (cfg.batteryThreshold != null) {
      description = "Save claude code sessions when the battery is about to die";
      serviceConfig = {
        Type = "oneshot";
        # hides the per-minute Starting/Finished lines from the journal
        LogLevelMax = "notice";
      };
      script = ''
        for bat in /sys/class/power_supply/BAT*; do
          [ -e "$bat/capacity" ] || continue
          if [ "$(cat "$bat/status")" = Discharging ] && [ "$(cat "$bat/capacity")" -le ${toString cfg.batteryThreshold} ]; then
            ${config.systemd.package}/bin/systemctl --no-block start agent-sessions-save.service
          fi
        done
      '';
    };

    systemd.timers.agent-sessions-battery-check = lib.mkIf (cfg.batteryThreshold != null) {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = "1min";
        AccuracySec = "15s";
      };
    };
  };
}
