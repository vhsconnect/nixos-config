{ pkgs, ... }:
rec {
  tiny = with pkgs; [
    # guiPackages
    alacritty
    evince
    gedit
    nautilus
    # x11
    wdisplays
    xwallpaper
    libnotify
    # hardware mgmt
    acpi
    # applets
    networkmanagerapplet
    #packages
    coreutils
    #audio
    nerd-fonts.hack
    # utils
    eza
    silver-searcher-ng
    fd
    lsof
    jq
    tree
    bat
    magic-wormhole-rs
    inotify-tools
    # shell
    fish
    # lsp / formatters
    nixfmt

  ];

  essential =
    tiny
    ++ (with pkgs; [
      # themePackages
      xfce4-icon-theme
      # guiPackages
      signal-desktop
      # display
      signal-desktop
      # x11
      arandr
      #audio
      jamesdsp
      # utils
      sd # find alternative
      tmux
      typescript-language-server
      # lang
      babashka
    ]);

}
