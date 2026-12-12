{ pkgs, user, ... }:

let
  theme = import (../themes/. + "/${user.theme}.nix");
in
with theme;
{

  programs.tmux.enable = true;
  programs.tmux.terminal = "tmux-256color";
  programs.tmux.extraConfig = ''
    # No delay in Vim
    set -s escape-time 0

    # remap prefix from accessing tmux commands
    unbind C-b
    set-option -g prefix C-a
    bind-key C-a send-prefix

    # remap splits
    # split panes using | and -
    bind | split-window -h
    bind - split-window -v
    unbind '"'
    unbind %

    # navigate-panes
    #bind -n M-Left select-pane -L
    #bind -n M-Right select-pane -R
    #bind -n M-Up select-pane -U
    #bind -n M-Down select-pane -D
    #bind -n M-Space select-pane -t :.+

    # resize panes
    bind -r h resize-pane -L 3
    bind -r j resize-pane -D 3
    bind -r k resize-pane -U 3
    bind -r l resize-pane -R 3
    bind -r Left resize-pane -L 3
    bind -r Down resize-pane -D 3
    bind -r Up resize-pane -U 3
    bind -r Right resize-pane -R 3

    # Reload config
    bind r source-file ~/.tmux.conf

    # Enable mouse control
    set -g mouse on
    bind -n WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
    bind -n WheelDownPane select-pane -t= \; send-keys -M

    # roller mouse support for scrolling, ignore default
    bind -n M-WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
    bind -n M-WheelDownPane select-pane -t= \; send-keys -M
    bind -T copy-mode-vi M-WheelUpPane select-pane \; send-keys -X -N 5 scroll-up
    bind -T copy-mode-vi M-WheelDownPane select-pane \; send-keys -X -N 5 scroll-down

    # Display
    set -g base-index 1
    set -g pane-base-index 1
    set-option -g visual-activity on
    set-window-option -g monitor-activity on

    # Current window should stand out
    set -g window-status-current-style fg=green,bg=black

    # remote control (pi, claude)
    set -g extended-keys on
    set -g focus-events on

    # Sync bat theme
    set -ga update-environment "BAT_THEME"
    set -ga update-environment "WAYLAND_DISPLAY"

    # vi mode
    set-window-option -g mode-keys vi

    # alternate pane navigation
    is_vim="ps -o state= -o comm= -t '#{pane_tty}' \
        | grep -iqE '^[^TXZ ]+ +(\\S+\\/)?g?(view|n?vim?x?)(diff)?$'"
    bind-key -n 'C-h' if-shell "$is_vim" "send-keys C-h"  "select-pane -L"
    bind-key -n 'C-j' if-shell "$is_vim" "send-keys C-j"  "select-pane -D"
    bind-key -n 'C-k' if-shell "$is_vim" "send-keys C-k"  "select-pane -U"
    bind-key -n 'C-l' if-shell "$is_vim" "send-keys C-l"  "select-pane -R"
    bind-key -T copy-mode-vi C-h select-pane -L
    bind-key -T copy-mode-vi C-j select-pane -D
    bind-key -T copy-mode-vi C-k select-pane -U
    bind-key -T copy-mode-vi C-l select-pane -R

    ### THEME ###

    # Status bar background and foreground (idle state)
    set -g status-style "bg=${secondary},fg=${main}"

    # Left side of status bar (session info)
    set -g status-left-length 50
    set -g status-left-style "bg=${accent},fg=${secondary},bold"
    set -g status-left " #S "

    # Window status formats
    # Default window (inactive)
    set -g window-status-style "bg=${secondary},fg=${accent2}"
    set -g window-status-format " #I:#W "

    # Current/active window
    set -g window-status-current-style "bg=#{main},fg=${secondary},bold"
    set -g window-status-current-format " #I:#W "

    # Activity/bell states (high contrast warnings)
    set -g window-status-activity-style "bg=${urgent},fg=${main},bold"
    set -g window-status-bell-style "bg=${urgent},fg=${main},bold,blink"

    # Command line colors (when typing commands)
    set -g message-style "bg=${main},fg=${secondary},bold"
    set -g message-command-style "bg=#ffeb3b,fg=${secondary},bold"

    # Pane border colors
    set -g pane-border-style "fg=#4a5568"
    set -g pane-active-border-style "fg=${main},bold"

    # Copy mode colors (when in copy mode)
    set -g mode-style "bg=#4caf50,fg=${main},bold"

    # Clock mode colors (Ctrl-b t)
    set -g clock-mode-colour "${accent2}"
    set -g clock-mode-style 24

    # Additional high-contrast states
    # These cover various tmux states and modes

    # Pane selection indicator
    set -g display-panes-colour "#ffeb3b"
    set -g display-panes-active-colour "${urgent}"
    set -g display-panes-time 2000

    # Search highlighting in copy mode
    set -g copy-mode-match-style "bg=${urgent},fg=${main}"
    set -g copy-mode-current-match-style "bg=${urgent},fg=${main},bold"

    # Synchronized panes indicator (when panes are synchronized)
    set -g window-status-format "#{?synchronize-panes,#[bg=${urgent}]#[fg=${main}]#[bold] SYNC ,} #I:#W "
    set -g window-status-current-format "#{?synchronize-panes,#[bg=${urgent}]#[fg=${main}]#[bold] SYNC ,}#[bg=${main}]#[fg=${secondary}]#[bold] #I:#W "

    # Enable activity monitoring for visual feedback
    set -g monitor-activity on
    set -g visual-activity off  # Don't show messages, just use colors
    set -g monitor-bell on
    set -g visual-bell off

    # Optional: Enable true color support if your terminal supports it
    set -g default-terminal "screen-256color"
    set -ga terminal-overrides ",*256col*:Tc"
    # claude bug - highlighting escape code
    set -ag terminal-overrides ',*:bce'

    # better support for modern terminal standards
    set -g extended-keys-format csi-u

    # clipboard works through ssh
    set -g set-clipboard on
    set -g allow-passthrough on
    set -as terminal-features ',*:clipboard'

  '';
  programs.tmux.plugins = [
    { plugin = pkgs.tmuxPlugins.tmux-fzf; }
    {
      plugin = pkgs.tmuxPlugins.tmux-thumbs;
      extraConfig = ''
        set -g @thumbs-key f
        set -g @thumbs-command 'tmux set-buffer -w -- {}'

        # set -g @thumbs-fg-color '#e5e1e9'
        # set -g @thumbs-bg-color '#434078'
        # set -g @thumbs-hint-fg-color '#ebb9d0'
        # set -g @thumbs-hint-bg-color '#434078'

      '';

    }
  ];
}
