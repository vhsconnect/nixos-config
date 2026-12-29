{
  user,
  pkgs,
  ...
}:
let
  theme = import (../themes/. + "/${user.theme}.nix");

  nav-script =
    # bash
    ''

      #!/usr/bin/env bash
      MODE=$1
      DIRECTION=$2
      FORWARD=$3

      TREE=$(swaymsg -t get_tree)
      EFFECTIVE=$(echo "$TREE" | jq '
          def effective_ancestor($root):
              . as $current_id |
              ($root | [.. | objects | select(
                  .nodes? and (.nodes | type == "array") and
                  (.nodes | any(.id? == $current_id))
              )] | last) as $parent |
              if ($parent | type) == "object" and
                 ($parent.layout? == "tabbed" or $parent.layout? == "stacked") then
                  $parent.id | effective_ancestor($root)
              else
                  $current_id
              end
          ;

          . as $root |
          ($root | .. | objects | select(.focused? == true) | .id) | effective_ancestor($root) as $eid |
          $root | .. | objects | select(.id? == $eid) | .rect
      ')
      E_Y=$(echo "$EFFECTIVE" | jq '.y')
      E_H=$(echo "$EFFECTIVE" | jq '.height')

      WS=$(swaymsg -t get_workspaces | jq '.[] | select(.focused==true)')
      WS_Y=$(echo "$WS" | jq '.rect.y')
      WS_H=$(echo "$WS" | jq '.rect.height')
      WS_NUM=$(echo "$WS" | jq '.num')
      CURRENT_OUTPUT=$(echo "$WS" | jq -r '.output')

      OUTPUT_WS=$(swaymsg -t get_workspaces | jq "[.[] | select(.output==\"$CURRENT_OUTPUT\") | .num] | sort[]")

      case "$DIRECTION" in
          up)   AT_EDGE=$(( E_Y <= WS_Y + 20 )) ;;
          down) AT_EDGE=$(( E_Y + E_H >= WS_Y + WS_H - 20 )) ;;
      esac

      if [ "$AT_EDGE" = "1" ]; then
          if [ "$FORWARD" = "1" ]; then
              TARGET=$(echo "$OUTPUT_WS" | awk -v cur="$WS_NUM" '$1 > cur {print $1; exit}')
          else
              TARGET=$(echo "$OUTPUT_WS" | awk -v cur="$WS_NUM" '$1 < cur {print $1}' | tail -1)
          fi

          if [ -n "$TARGET" ]; then
              case "$MODE" in
                  focus) swaymsg workspace "$TARGET" ;;
                  move)  swaymsg move container to workspace "$TARGET", workspace "$TARGET" ;;
              esac
          fi
      else
          case "$MODE" in
              focus) swaymsg focus "$DIRECTION" ;;
              move)  swaymsg move "$DIRECTION" ;;
          esac
      fi

    '';

  move = pkgs.writeScriptBin "exe" nav-script;

  # nav-v2 is a variant of nav-script above (which is left untouched).
  # Same interface, but mod+j/k can step into ONE empty workspace past the
  # last populated one (never chains further), and mod+shift+j/k can drop
  # a window onto that empty workspace.
  nav-v2 = pkgs.writeScriptBin "nav-v2" (builtins.readFile ./nav-v2.sh);

  # rc-rofi is a tree (script + actions/ + lib/) that locates its actions at runtime
  # via readlink -f, so we package the whole dir and force the exec bit git may drop.
  rc-rofi = pkgs.runCommand "rc-rofi" { } ''
    install -dm755 $out/bin $out/share/rc-rofi
    cp -r ${../scripts/rc-rofi}/. $out/share/rc-rofi/
    chmod -R u+w,go+rX $out/share/rc-rofi
    find $out/share/rc-rofi -type f -exec chmod a+x {} \;
    ln -s ../share/rc-rofi/rc-rofi $out/bin/rc-rofi
  '';

in
{
  imports = [ ./waybar2.nix ];
  home.packages = with pkgs; [
    swaylock
    swayidle
    wl-clipboard
    shotman
    grim
    xscreensaver
    font-awesome
    wdisplays
    xhost
  ];

  services.cliphist = {
    enable = true;
    extraOptions = [
      "-max-dedupe-search"
      "10"
      "-max-items"
      "100"
    ];
  };

  programs.zsh.shellAliases = {
    clip = "cliphist-rofi | rofi -show -dmenu| wl-copy";
  };

  home.file = {

    ".config/sway/config" = {
      enable = true;

      text = builtins.concatStringsSep "\n" [
        (builtins.readFile ../sway/config)
        (import ../sway/swayHacks.nix)
        (if user.host == "mbison" then "workspace 10 output DP-2" else "")
        #
        ''

          output * background ~/.background-image fill

          bar {
            swaybar_command ${pkgs.waybar}/bin/waybar
          }

          set $left h
          set $down j
          set $up k
          set $right l


          # Move your focus around
          bindsym $mod+$left focus left
          bindsym $mod+$down exec "${nav-v2}/bin/nav-v2 focus down 1"
          bindsym $mod+$up exec "${nav-v2}/bin/nav-v2 focus up 0"
          bindsym $mod+$right focus right
          # Or use $mod+[up|down|left|right]
          bindsym $mod+Left focus left
          bindsym $mod+Down focus down
          bindsym $mod+Up focus up
          bindsym $mod+Right focus right

          # Move the focused window with the same, but add Shift
          bindsym $mod+Shift+$left move left
          bindsym $mod+Shift+$right move right

          # Move the focused window across workspaces
          bindsym $mod+Shift+$down exec "${nav-v2}/bin/nav-v2 move down 1"
          bindsym $mod+Shift+$up exec "${nav-v2}/bin/nav-v2 move up 0"

          # Ditto, with arrow keys
          bindsym $mod+Shift+Left move left
          bindsym $mod+Shift+Down move down
          bindsym $mod+Shift+Up move up
          bindsym $mod+Shift+Right move right

          mode "resize" {
              bindsym $left resize shrink width 20px
              bindsym $down resize grow height 20px
              bindsym $up resize shrink height 20px
              bindsym $right resize grow width 20px

              # Ditto, with arrow keys
              bindsym Left resize shrink width 20px
              bindsym Down resize grow height 20px
              bindsym Up resize shrink height 20px
              bindsym Right resize grow width 20px

              # Return to default mode
              bindsym Return mode "default"
              bindsym Escape mode "default"
          }



          client.focused          ${theme.secondary} ${theme.secondary} ${theme.main} ${theme.secondary}
          client.focused_inactive ${theme.main} ${theme.main} ${theme.secondary} ${theme.secondary}
          client.unfocused        ${theme.main} ${theme.main} ${theme.secondary} ${theme.secondary}
          client.urgent           ${theme.secondary} ${theme.accent2} ${theme.accent2} ${theme.secondary}


          # startup applications
          exec "sh -c 'sleep 2s' && ${pkgs.blueman}/bin/blueman-applet" 
          exec "sh -c 'sleep 2s' && ${pkgs.networkmanagerapplet}/bin/nm-applet" 
          exec "sh -c 'sleep 2s' && ${pkgs.jamesdsp}/bin/jamesdsp --tray" 
          exec_always ${user.monitorsCmd}

        ''
      ];
    };

  };

}
