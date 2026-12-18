{
  pkgs,
  lib,
  user,
  ...
}:
with lib;
with builtins;
let
  fonts = (import ../fonts.nix { }).fonts;
  fontString = pipe fonts [
    (map (mapAttrs (key: value: "${key}:${value}")))
    (foldr (a: b: a // b) { })
    attrValues
    (concatStringsSep " ")
  ];
  volume = pkgs.writeScriptBin "volume" (builtins.readFile ./volume.bb);

  lock = pkgs.writeShellScriptBin "lock" ''
    exec ${pkgs.swaylock-effects}/bin/swaylock \
      --daemonize \
      --screenshots \
      --effect-blur 7x5 \
      --effect-vignette 0.5:0.5 \
      --fade-in 0.2 \
      --clock \
      --indicator \
      --indicator-radius 100 \
      --indicator-thickness 7 \
      --ring-color 7FFFD4 \
      --key-hl-color 3D140B \
      --inside-color 00000088 \
      --line-color 00000000 \
      --separator-color 00000000 \
      --text-color ffffff \
      --show-failed-attempts \
      --ignore-empty-password \
      "$@"
  '';

  allight = pkgs.writeScriptBin "allight" ''
    #! /usr/bin/env bash

    A="ansi"
    B="GitHub"

    M="${user.darkVimTheme}"
    N="${user.lightVimTheme}"

    C="\$DARK_FZF_TAB"
    D="\$LIGHT_FZF_TAB"

    chterm --pick=${user.lightAlacrittyTheme}.toml -t

    sed -i "s/$A/$B/" ~/.zstuff
    sed -i "s/$C/$D/" ~/.zstuff
    sed -i "s/$M/$N/" ~/.zstuff

    # system lightmode 
    ${pkgs.dconf}/bin/dconf write \
            /org/gnome/desktop/interface/color-scheme "'prefer-light'"

  '';
  aldark = pkgs.writeScriptBin "aldark" ''
    #! /usr/bin/env bash

    A="GitHub"
    B="ansi"

    M="${user.lightVimTheme}"
    N="${user.darkVimTheme}"

    C="\$LIGHT_FZF_TAB"
    D="\$DARK_FZF_TAB"

    chterm --pick=${user.darkAlacrittyTheme}.toml -t

    sed -i "s/$A/$B/" ~/.zstuff
    sed -i "s/$C/$D/" ~/.zstuff
    sed -i "s/$M/$N/" ~/.zstuff

    # system darkmode
    ${pkgs.dconf}/bin/dconf write \
            /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
  '';

  pfire = pkgs.writeScriptBin "pfire" ''
    #! /usr/bin/env bash
    firefox --private-window
  '';
  c-unsecure = pkgs.writeScriptBin "c-unsecure" ''
    #! /usr/bin/env bash 
    chromium --disable-web-security --user-data-dir="Public/chromium"
  '';

  _dl-process = pkgs.writeScriptBin "_dl-process" (import ./dlProcess.nix { inherit pkgs; }).script;

  watchexec = pkgs.writeScriptBin "watchexec" ''
    #!/usr/bin/env bash

    FILE="$1"

    if [ ! -f "$FILE" ]; then
    	echo "Error: File '$FILE' does not exist"
    	exit 1
    fi

    if [ $# -lt 3 ] || [ "$2" != "--" ]; then
    	if [ ! -x "$FILE" ]; then
    		echo "Error: File '$FILE' is not executable"
    		echo "Make it executable with: chmod +x $FILE"
    		exit 1
    	fi

    	while inotifywait -e close_write $1; do $1; done
    	exit 1

    fi

    shift 2      
    COMMAND="$*"


    echo "working ._."

    while inotifywait -e close_write "$FILE" 2>/dev/null; do
    	echo "File changed, running: $COMMAND"
    	eval "$COMMAND"
    done
  '';
  nix-watch-exec = pkgs.writeScriptBin "nix-watch-exec" ''

    #!/usr/bin/env bash
    echo "watching..."
    while inotifywait -e close_write "$1"; do
    	nix eval --expr "builtins.getAttr \"x\" (import $(realpath "$1") { lib = (import <nixpkgs> {}).lib;  pkgs = (import <nixpkgs> {}).pkgs; })" --impure
    done
  '';

  keys = pkgs.writeScriptBin "keys" ''
    #! /usr/bin/env bash

    xmodmap -e "clear control"
    xmodmap -e "clear mod1"
    xmodmap -e "clear mod4"
    xmodmap -e "keycode 37 = Alt_L Meta_L"
    xmodmap -e "keycode 105 = Alt_R Meta_R"
    xmodmap -e "keycode 64 = Control_L"
    xmodmap -e "keycode 133 = Control_R"
    xmodmap -e "add control = Control_L Control_R"
    xmodmap -e "add mod1 = Alt_L Meta_L"
    xmodmap -e "remove lock = Caps_Lock" # disable capslock functionality from CAPS_LOCK
    xmodmap -e "add mod1 = Caps_Lock" #add ALT to capslock
    xmodmap -e "keycode 66 = Alt_R" #assign keycode
  '';
  controlcaps = pkgs.writeScriptBin "controlcaps" ''
    #! /usr/bin/env bash
    xmodmap -e "remove Lock = Caps_Lock" 
    xmodmap -e "remove Control = Control_L"
    xmodmap -e "remove Lock = Control_L" 
    xmodmap -e "remove Control = Caps_Lock"
    xmodmap -e "keysym Control_L = Caps_Lock"
    xmodmap -e "keysym Caps_Lock = Control_L"
    xmodmap -e "add Lock = Caps_Lock" 
    xmodmap -e "add Control = Control_L" 
  '';

  xwall = pkgs.writeScriptBin "xwall" ''
    #! /usr/bin/env bash
    xwallpaper --screen 0 --stretch ~/.background-image
  '';

  monitorsDisconnected = pkgs.writeScriptBin "monitorsDisconnected" ''
    #! /usr/bin/env zsh
    xrandr --output HDMI2 --off --output DP1 --off
  '';
  robl = pkgs.writeScriptBin "robl" (builtins.readFile ./robl);
  oneoff = pkgs.writeScriptBin "oneoff" (builtins.readFile ./oneoff.sh);
  eshell = pkgs.writeScriptBin "eshell" (builtins.readFile ./eshell.bb);
  nixrun = pkgs.writeScriptBin "nixrun" (builtins.readFile ./nixrun.sh);
  rave-connect = pkgs.writeScriptBin "rave-connect" (builtins.readFile ./rave-connect.sh);
  downgrade-video = pkgs.writeScriptBin "downgrade-video" (builtins.readFile ./downgrade-video.sh);
  dorebase = pkgs.writeScriptBin "dorebase" (builtins.readFile ./dorebase.sh);
  chterm = pkgs.writeScriptBin "chterm" (builtins.readFile ./chterm.sh);
  changefont = pkgs.writeScriptBin "changefont" ''
    chterm -f "${fontString}"
  '';
  changetheme = pkgs.writeScriptBin "changetheme" ''
    chterm -t
  '';
  boomer = pkgs.writeScriptBin "boomer" ''
    #! /usr/bin/env fish

    # Tip
    # Install as an autoload function for best results:

    function pr-review --description "fzf an open PR, worktree it, review with codeboomer"
        command -q gh
        or begin
            echo "pr-review: gh is not installed" >&2
            return 1
        end

        command -q fzf
        or begin
            echo "pr-review: fzf is not installed" >&2
            return 1
        end

        set -l repo_root (git rev-parse --show-toplevel 2>/dev/null)
        if test -z "$repo_root"
            echo "pr-review: not inside a git repository" >&2
            return 1
        end

        set -l repo (basename $repo_root)

        # number, title, branch, author — fzf gets the PR number in {1}
        set -l sel (gh pr list \
            --limit 100 \
            --json number,title,headRefName,author \
            --jq '.[] | [.number, .title, .headRefName, .author.login] | @tsv' \
            | fzf \
                --header='Pick a PR to review' \
                --delimiter='\t' \
                --preview-window='right:70%:wrap' \
                --preview='gh pr view {1}; echo; gh pr diff {1}')
        if test -z "$sel"
            return 1
        end

        set -l number (string match -r '^[0-9]+' -- $sel)
        set -l branch (gh pr view $number --json headRefName --jq .headRefName)

        # one folder out from the repo root: ../<repo>-pr-<number>
        set -l wt (dirname $repo_root)/$repo-pr-$number

        git fetch origin $branch
        or return 1

        if not test -d $wt
            git worktree add -B pr-$number $wt origin/$branch
            or return 1
        end

        cd $wt
        or return 1

        git reset --hard origin/$branch
        or return 1

        set -l install (printf '%s\n' \
            'no installation' \
            'npm i' \
            'nix run nixpkgs#pnpm -- i' \
            | fzf --header='Install dependencies?' --no-sort)
        switch "$install"
            case 'npm i'
                npm i
                or echo "pr-review: npm i failed, continuing" >&2
            case 'nix run nixpkgs#pnpm -- i'
                nix run nixpkgs#pnpm -- i
                or echo "pr-review: pnpm i failed, continuing" >&2
        end

        nvim . -c "Codeboomer LaunchReviewer"
    end

    pr-review
  '';
  clone = pkgs.writeScriptBin "clone" ''
    #! /usr/bin/env fish

    argparse 'u/user=' -- $argv


    if set -q _flag_help
        echo "Usage: script_name [options] [positional arguments]"
        echo "Options:"
        echo "  -h/--help     Show this help message"
        echo "  -u/--user     User name (required)"
        return 0
    end


    if not set -q _flag_user
        echo "Error: --user option is required"
        return 1
    end

    if test -z "$_flag_user"
        echo "Error: --user must have a value"
        return 1
    end


    echo $_flag_user

    gh repo list $_flag_user --limit 100 --json name | jq 'map(.name)' | jq -r '.[]' | fzf | xargs -I {} bash -c "gh repo clone '$_flag_user/{}'"

  '';
  changels = pkgs.writeScriptBin "changels" (builtins.readFile ./chls.fish);
  changecompletion = pkgs.writeScriptBin "changecompletion" ''
    #! /usr/bin/env bash

    Y="export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=$1'"
    sed -i "/ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE/c\\$Y" ~/.zstuff
  '';
  pskill = pkgs.writeScriptBin "pskill" ''
    #! /usr/bin/env bash

    search_term="$1"

    selected_processes=$(ps -e |
    	grep -i "$search_term" |
    	fzf --multi \
    		--header="kill" \
    		--layout=reverse \
    		--border \
    		--preview="echo {}" \
    		--preview-window=down:3:wrap)

    pids=$(echo "$selected_processes" | awk '{print $1}')

    for pid in $pids; do
    	if kill -15 "$pid" 2>/dev/null; then
    		echo "$pid stopped gracefully"
    	else
    		if kill -9 "$pid" 2>/dev/null; then
    			echo "$pid force killed"
    		else
    			echo "$pid is going berserk, failed to force kill"
    		fi
    	fi
    done

  '';
  vpn = pkgs.writeScriptBin "vpn" ''
    #! /usr/bin/env fish 

    set config_path /home/vhs/SShark/

    switch $argv[1]
        case -c
            set selected_path (find $config_path -type f | fzf --height 40% --reverse)
            set conn_name (basename $selected_path | cut -d '.' -f1)
            echo $conn_name
            if test -n "$selected_path"
                nmcli connection import type wireguard file $selected_path
                nmcli connection modify $conn_name connection.autoconnect no
            end
        case -d
            set deletion_config (nmcli connection show | grep wireguard | awk '{print $1}' | fzf --height 40%)
            nmcli connection delete "$deletion_config"
        case '*'
            echo "Usage: "(status filename)" [-c|-d]"
            echo "  -c    Connect mode - select path with fzf"
            echo "  -d    Disconnect mode"
            exit 1
    end

  '';
  init-br = pkgs.writeScriptBin "init-br" ''
    #! /usr/bin/env bash

    # Usage: ssh <target>  "bash -c 'init-br <path>'"

    REPO_PATH=$1

    if [[ ! "$REPO_PATH" == *.git ]]; then
    	echo "Error: Repository path must end with '.git'" >&2
    	exit 1
    fi

    sudo -u git git init --bare "$REPO_PATH"

  '';
  cleanfilenames = pkgs.writeScriptBin "cleanfilenames" ''
    #! /usr/bin/env bash

    find . -type f | while read -r file; do
      newname=$(echo "$file" | sed 's/ \[.\{10,11\}\]//')
    	if [ "$file" != "$newname" ]; then
    		mv "$file" "$newname"
    	fi
    done

    find . -depth -name "* *" -execdir ${pkgs.rename}/bin/rename "s/ /_/g" "{}" \;
    find . -depth -name "*'*" -execdir ${pkgs.rename}/bin/rename "s/\'/_/g" "{}" \;
    find . -depth -name "*(*" -execdir ${pkgs.rename}/bin/rename "s/\(/_/g" "{}" \;
    find . -depth -name "*)*" -execdir ${pkgs.rename}/bin/rename "s/\)/_/g" "{}" \;
    find . -depth -name "*[*" -execdir ${pkgs.rename}/bin/rename "s/\\[/_/g" "{}" \;
    find . -depth -name "*]*" -execdir ${pkgs.rename}/bin/rename "s/\\]/_/g" "{}" \;
    find . -depth -name "*#*" -execdir ${pkgs.rename}/bin/rename "s/\\#/_/g" "{}" \;
    find . -depth -name "*$*" -execdir ${pkgs.rename}/bin/rename "s/\\$/_/g" "{}" \;
    find . -depth -name "*&*" -execdir ${pkgs.rename}/bin/rename "s/\\&/and/g" "{}" \;
    find . -depth -name "*,*" -execdir ${pkgs.rename}/bin/rename "s/\\,//g" "{}" \;

  '';
  agent-sessions = import ./agent-sessions.nix { inherit pkgs; };

  bootstrap-config = pkgs.writers.writeFishBin "__bootstrap-config" ''
    # prompts for user, gpg keys, path for ssh, path for config

      function prompt_fzf
          set -l question $argv[1]
          set -l command $argv[2]
          set -l varname $argv[3]

          set -l chosen (eval $command | fzf --prompt="$question > " --height=40% --border --layout=reverse)

          if test -z "$chosen"
              set -g $varname ""
              return 1
          end

          set -g $varname $chosen
      end

      function prompt
          set -l question $argv[1]
          set -l varname $argv[3]
          set -l default $argv[2]

          if test -n "$default"
              read -P "$question [$default]: " -l raw
              set raw (string trim -- $raw)
              set -g $varname (test -n "$raw"; and echo $raw; or echo $default)
          else
              read -P "$question: " -l raw
              set -g $varname (string trim -- $raw)
          end
      end

      prompt "Which user" \
          vhs \
          USER

      prompt "Which second user: ssh keys only" \
          office \
          USER2

      echo "Creating the ssh keys"

      sudo -u $USER ssh-keygen \
          -t ed25519 \
          -C "90valentin@gmail.com" \
          -f /home/$USER/.ssh/id_ed25519

      sudo -u $USER ssh-keygen \
          -t ed25519 \
          -C "90valentin@gmail.com" \
          -f /home/$USER2/.ssh/id_ed25519

      echo "creating nixos-config directory"

      prompt "Where do you want to pull nixos-config" \
          /home/common/SConfig/ \
          NIXOS_CONFIG_PATH

      mkdir -p $NIXOS_CONFIG_PATH
      cd $NIXOS_CONFIG_PATH
      chown $USER
      git clone https://github.com/vhsconnect/nixos-config

      echo "setting up gpg keys for gnupg"

      prompt "where is the asc file" \
          /home/$USER/gpg.asc \
          KEYS

      set TARGET_HOME "/home/$USER/.gnupg"

      sudo -u $USER gpg --import $KEYS

      gpg --homedir $TARGET_HOME \
          --list-packets $KEYS \
          | awk '/keyid:/{print $2}' \
          | tail -n 1 \
          | xargs -I {} echo "{}:6:" \
          | gpg --import-ownertrust

      chown $USER -R $TARGET_HOME

  '';

in
{
  imports = [ ./displays.nix ];

  home.packages = [
    allight
    aldark
    pfire
    c-unsecure
    watchexec
    nix-watch-exec
    keys
    monitorsDisconnected
    robl
    oneoff
    eshell
    nixrun
    rave-connect
    downgrade-video
    controlcaps
    xwall
    dorebase
    changefont
    changetheme
    chterm
    clone
    changels
    changecompletion
    pskill
    vpn
    init-br
    boomer
    cleanfilenames
    _dl-process
    bootstrap-config
    agent-sessions
    volume
    lock
  ];
}
