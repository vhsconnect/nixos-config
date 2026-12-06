{ pkgs, ... }:
{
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

  essential = with pkgs; [
    # themePackages
    xfce4-icon-theme
    # guiPackages
    signal-desktop
    alacritty
    evince
    gedit
    nautilus
    # display
    signal-desktop
    # x11
    arandr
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
    jamesdsp
    # fonts
    nerd-fonts.hack
    # utils
    eza
    silver-searcher-ng
    fd
    sd # find alternative
    lsof
    tmux
    jq
    tree
    bat
    magic-wormhole-rs
    inotify-tools
    typescript-language-server
    # shell
    fish
    # lang
    babashka
    # lsp / formatters
    nixfmt
    # android
    android-tools
  ];

}
