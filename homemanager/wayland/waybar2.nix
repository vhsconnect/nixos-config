{
  user,
  pkgs,
  ...
}:

let
  theme = import (../themes/. + "/${user.theme}.nix");

  dunstCombination = {
    colorBase = theme.theme.dunstFrameAndText or theme.secondary;
    colorPop = theme.dunstBackground or theme.accent3;

  };
  tmuxCombination = {
    colorBase = theme.theme.dunstFrameAndText or theme.secondary;
    colorPop = theme.main;
  };

  themeMap = {
    "summerFruit" = tmuxCombination;
    "silk" = tmuxCombination;
  };

  combination = themeMap.${user.theme} or dunstCombination;

  waybarStyles =
    {
      background,
      background-module,
      foreground,
      accent,
      warning,
      critical,
      workspaceBackground,
      workspaceForeground,
      unset,
    }:
    {
      enable = true;
      text = # css
        ''
          window#waybar {
              ${if unset then "all:unset;" else "background-color: ${background};"}
              font-family: "${user.secondaryFont}", Helvetica, Arial, sans-serif;
              font-size: 11;
          }

          #workspaces {
              margin: 2px 2px;
          }


          #workspaces button {
              padding: 0 6px;
              margin: 0;
              min-height: 0;
              min-width: 0;
              border: none;
              border-radius: 0;
              background-color: ${workspaceBackground};
              color: ${workspaceForeground};
          }

          #workspaces button.focused {
              background-color: ${workspaceForeground};
              color: ${workspaceBackground};
              border-radius: 0;
          }

          #workspaces button.urgent {
              background-color: OrangeRed;
              border-radius: 0;
          }

          #mode {
              background-color: #64727D;
          }

          #clock,
          #language,
          #custom-weather,
          #custom-netmon,
          #battery,
          #bluetooth,
          #cpu,
          #memory,
          #temperature,
          #backlight,
          #network,
          #pulseaudio,
          #custom-tailscale,
          #custom-github,
          #custom-smartd,
          #custom-disks,
          #custom-radio {
              padding: 0 10px;
              margin: 5px 3px; 
              color: ${background-module};
          }


          /* If workspaces is the leftmost module, omit left margin */
          .modules-left > widget:first-child > #workspaces {
              margin-left: 0;
          }

          /* If workspaces is the rightmost module, omit right margin */
          .modules-right > widget:last-child > #workspaces {
              margin-right: 0;
          }

          #pulseaudio-slider slider {
              min-height: 0px;
              min-width: 0px;
              opacity: 0;
              background-image: none;
              border: none;
              box-shadow: none;
          }
          #pulseaudio-slider trough {
              min-height: 10px;
              min-width: 80px;
              border-radius: 5px;
              background-color: ${background-module};
          }
          #pulseaudio-slider highlight {
              min-width: 10px;
              border-radius: 5px;
              background-color: ${accent};
          }


          #clock {
              background-color: ${background-module};
              color: ${foreground};
          }

          #language {
              background-color: ${background-module};
              color: ${foreground};
          }


          #battery {
              background-color: ${background-module};
              color: ${foreground};
          }

          #battery.charging {
              background-color: ${background-module};
              color: ${foreground};
          }

          @keyframes blink {
              to {
                  background-color: ${accent};
                  color: #000000;
              }
          }

          #battery.critical:not(.charging) {
              background-color: ${accent};
              color: ${foreground}; 
              animation-name: blink;
              animation-duration: 0.5s;
              animation-timing-function: linear;
              animation-iteration-count: infinite;
              animation-direction: alternate;
          }

          label:focus {
              background-color: ${background-module};
          }

          #cpu {
              background-color: ${background-module};
              color: ${foreground};
          }

          #cpu.warning {
              background-color: ${warning};
              color: rgba(0, 0, 0, 0.9);
          }

          #cpu.critical {
              background-color: ${critical};
              color: rgba(0, 0, 0, 0.9);
          }

          #memory {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-smartd {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-disks {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-disks.accent-on {
              background-color: ${accent};
              color: ${foreground};
          }

          #custom-tailscale {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-github {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-weather {
              background-color: ${background-module};
              color: ${foreground};
          }

          #backlight {
              background-color: ${background-module};
              color: ${foreground};
          }

          #network {
              background-color: ${background-module};
              color: ${foreground};

          }

          #network.disconnected {
              background-color: ${accent};
              color: ${foreground};
          }

          #pulseaudio.muted {
              background-color: ${background-module};
              color: ${accent};
          }

          #temperature {
              background-color: #f0932b;
              color : rgba(0, 0, 0, 0.9);
          }

          #temperature.critical {
              background-color: #eb4d4b;
              color : rgba(0, 0, 0, 0.9);
          }


          #custom-tailscale.green_text {
            background-color: green;
          }

          #custom-netmon {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-netmon.warning {
              background-color: ${warning};
              color: rgba(0, 0, 0, 0.9);
          }

          #custom-netmon.critical {
              background-color: ${critical};
              color: rgba(0, 0, 0, 0.9);
          }

          #custom-radio {
              background-color: ${background-module};
              color: ${foreground};
          }

          #custom-radio.audible {
              background-color: #f0932b;
              color : rgba(0, 0, 0, 0.9);
          }

        '';

    };
  opaqueBar = {
    ".config/waybar/style.css" = waybarStyles {
      background-module = "rgba(0, 0, 0, 0.2)";
      background = "rgba(0, 0, 0, 0.9)";
      foreground = "white";
      accent = theme.accent;
      warning = theme.accent2 or theme.accent;
      critical = theme.urgent or theme.accent;
      workspaceBackground = combination.colorBase;
      workspaceForeground = combination.colorPop;
      unset = false;

    };
  };
  dualBars = {
    ".config/waybar/style-dark.css" = waybarStyles {
      background-module = "transparent";
      background = "rgba(0, 0, 0, 0.97)";
      foreground = "white";
      accent = theme.accent;
      warning = theme.accent2 or theme.accent;
      critical = theme.urgent or theme.accent;
      workspaceBackground = combination.colorBase;
      workspaceForeground = combination.colorPop;
      unset = true;
    };

    ".config/waybar/style-light.css" = waybarStyles {
      # background-module = combination.color2;
      background-module = combination.colorPop;
      background = "white";
      #foreground = "rgba(0, 0, 0, 0.9)";
      foreground = "white";
      accent = theme.accent;
      warning = theme.accent2 or theme.accent;
      critical = theme.urgent or theme.accent;
      workspaceBackground = "white";
      workspaceForeground = combination.colorPop;
      unset = false;
    };

  };
in
{

  home.file = {
    ".config/waybar/config.jsonc" =
      let
        tailscale-check = pkgs.writeScriptBin "tailscale-check" (
          builtins.readFile ./scripts/tailscale-check
        );
        tailscale-toggle =
          pkgs.writeScriptBin "tailscale-toggle"

            (
              builtins.concatStringsSep "\n" [
                ''
                  #! /usr/bin/env fish
                  set ASKPASS "${pkgs.x11_ssh_askpass}/libexec/x11-ssh-askpass"
                ''
                (builtins.readFile ./scripts/tailscale-toggle)
              ]
            );
        weather = pkgs.writeScriptBin "exe" (builtins.readFile ./scripts/weather);
        netmon =
          pkgs.writeScriptBin "exe"
            (builtins.concatStringsSep "\n" [
              ''#! /usr/bin/env bash''
              ''export PATH="${pkgs.jq}/bin:${pkgs.gawk}/bin:$PATH"''
              (builtins.readFile ./scripts/netmon)
            ]);
        github =
          pkgs.writeScriptBin "exe" # bash
            ''
              count=`curl -u username:${user.ghk} https://api.github.com/notifications | jq '. | length'`
              echo '{"text":'$count',"tooltip":"$tooltip","class":"$class"}'
            '';
        disks =
          pkgs.writeScriptBin "exe" # fish
            ''
              #! /usr/bin/env fish

              set targets (df -BG --output=target $argv | tail -n +2 | string trim)
              set percentages (df -BG --output=pcent $argv | tail -n +2 | string trim)
              set availables (df -BG --output=avail $argv | tail -n +2 | string trim)

              set text

              for i in (seq (count $targets))
                  set -l target (basename $targets[$i])
                  set -a text "$target $percentages[$i]"
              end

              set tooltip

              for i in (seq (count $targets))
                  set -l target (basename $targets[$i])
                  set tooltip "$tooltip$target $percentages[$i] $availables[$i] left\n"
              end

              set class none

              for avail in $availables
                  set raw (echo $avail | awk '{gsub("G","",$1); print $1}')
                  if test $raw -lt 70
                      set class accent-on
                  end
              end

              set text (string join ' | ' $text)

              echo "{\"text\":\"$text\",\"tooltip\":\"$tooltip\", \"class\": \"$class\"}" 
            '';
        smartd =
          pkgs.writeScriptBin "exe" # bash
            ''
              #! /usr/bin/env bash

              # devices to check
              DEVICES=${builtins.concatStringsSep " " user.disks}

              # smartd inactive -> blue state
              if ! systemctl is-active --quiet smartd; then
              	echo '{"text":"SMART","class":"none","tooltip":"smartd not running"}'
              	exit 0
              fi

              bad=0
              tooltip=""

              for dev in $DEVICES; do
              	result=$(sudo smartctl -H "$dev" 2>/dev/null)

              	if echo "$result" | grep -qi "PASSED"; then
              		tooltip="$tooltip $dev: PASSED\n"
              	else
              		bad=1
              		tooltip="$tooltip $dev: FAILING\n"
              	fi
              done

              if [ "$bad" -eq 1 ]; then
              	echo "{\"text\":\"Disk Bad\",\"class\":\"accent-on\",\"tooltip\":\"$tooltip\"}"
              else
              	echo "{\"text\":\"Disk Ok\",\"class\":\"healthy\",\"tooltip\":\"$tooltip\"}"
              fi


            '';
      in

      {
        enable = true;
        text = # json
          ''
            [
              {
                  "modules-left": ["sway/workspaces"],
                  "position": "bottom",
                  "output": "DP-2",
                  "height": 24
              },
              {
                  "layer": "top",
                  "position": "bottom",
                  "output": "!DP-2",
                  "height": 24,
                  "spacing": 10,
                  "reload_style_on_change": true,
                  "no-center": true,
                  "modules-center": [],
                  "modules-left": ["sway/workspaces"],
                  "modules-right": [
                      "custom/radio",
                      "custom/github",
                      // "custom/smartd",
                      "custom/tailscale",
                      "network",
                      "custom/netmon",
                      "temperature",
                      "custom/disks",
                      "cpu",
                      "memory",
                      "battery",
                      "custom/weather",
                      "clock",
                      "sway/language",
                      "tray"
                  ],
                  "custom/notification": {
                      "tooltip": false,
                      "format": "",
                      "on-click": "swaync-client -t -sw",
                      "escape": true
                  },
                  "clock": {
                      "format": "{:%I:%M} ",
                      "format-alt": "{:%A, %B %d, %Y (%R)}",
                      "format-alt-click": 1,
                      "interval": 15,
                      "tooltip-format": "<tt>{calendar}</tt>"
                  },
                  "custom/netmon": {
                      "exec": "${netmon}/bin/exe",
                      "return-type": "json",
                      "interval": 2,
                      "tooltip": true,
                      "states": {
                          "warning": 50,
                          "critical": 300
                      }
                  },
                  "pulseaudio/slider": {
                      "format": ""
                  },
                  "network": {
                      "format": "{ifname} ",
                      "format-wifi": "({ifname} {signalStrength}%) ",
                      "format-disconnected": "disconnected",
                      "tooltip-format": "{ifname} via {gwaddr} 󰊗 \n {ipaddr}/{cidr} 󰊗 \n {bandwidthDownBytes} / {bandwidthUpBytes}",
                      "max-length": 100,
                      "interval": 10,
                      "on-click": "nm-connection-editor"
                  },
                  "temperature": {
                      "hwmon-path": "${user.hwmonPath}",
                      "format": "{temperatureC}°C "
                  },
                  "battery": {
                      "interval": 1,
                      "states": {
                          "good": 95,
                          "warning": 30,
                          "critical": 20
                      },
                      "format": "{icon} {capacity}%",
                      "format-charging": "󰂄 {capacity}%",
                      "format-plugged": "󰂄  {capacity}%",
                      "format-alt": "{icon} {time}",
                      "format-icons": ["󰁻", "󰁼", "󰁾", "󰂀", "󰂂", "󰁹"]
                  },
                  "cpu": {
                      "format": "C {usage}%",
                      "interval": 5,
                      "tooltip": true,
                      "states": {
                          "warning": 50,
                          "critical": 80
                      }
                  },
                  "memory": {
                      "format": "R {percentage}%"
                  },
                  "tray": {
                      "icon-size": 18,
                      "spacing": 10
                  },
                  "sway/language": {
                      "format": "{flag}",
                      "tooltip-format": "{long}\\nClick to switch layout",
                      "on-click": "swaymsg input type:keyboard xkb_switch_layout next"
                  },
                  "custom/tailscale": {
                      "exec": "${tailscale-check}/bin/tailscale-check",
                      "return-type": "json",
                      "restart-interval": 4,
                      "interval": 10,
                      "format": "  {}",
                      "on-click": "${tailscale-toggle}/bin/tailscale-toggle",
                  },
                  "custom/radio": {
                      "exec": "radio metadata --waybar",
                      "exec-if": "test -S \"$XDG_RUNTIME_DIR/radio.sock\"",
                      "return-type": "json",
                      "restart-interval": 4,
                      "interval": 2,
                      "format": "  {}",
                      "tooltip": true,
                      "on-click": "radio toggle --waybar",
                  },
                  "custom/weather": {
                      "exec": "${weather}/bin/exe ${user.location}",
                      "return-type": "simple",
                      "restart-interval": 4,
                      "interval": 10,
                      "format": "{}",
                      "on-click": "xdg-open https://www.google.com/search?q=weather"
                  },
                  "custom/github": {
                      "exec": "${github}/bin/exe",
                      "return-type": "json",
                      "restart-interval": 4,
                      "interval": 600,
                      "format": "  {}",
                      "on-click": "xdg-open https://github.com/notifications"
                  },
                  "custom/disks": {
                      "exec": "${disks}/bin/exe ${builtins.concatStringsSep " " user.disks}",
                      "return-type": "json",
                      "restart-interval": 4,
                      "interval": 60,
                      "format": "  {}",
                      "tooltip": true
                  },
                  "custom/smartd": {
                      "exec": "${smartd}/bin/exe",
                      "return-type": "json",
                      "restart-interval": 4,
                      "interval": 600,
                      "format": "  {}",
                      "tooltip": true
                  }
                }
              ]

          '';
      };

  }
  // (if user.opaqueBars then opaqueBar else dualBars);

  programs.waybar = {
    enable = true;
    systemd = {
      enable = false;
      targets = [ "sway-session.target" ];
    };
  };

}
