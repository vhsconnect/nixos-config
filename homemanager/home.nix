{
  inputs,
  _imports,
  stdenv,
  user,
  pkgs,
  ...
}:
{
  nixpkgs = {
    config = {
      allowUnfree = true;
      #permittedInsecurePackages = [ "electron-22.3.27" ];
    };
    overlays = import ./overlays.nix inputs stdenv.hostPlatform.system;
  };
  imports = _imports ++ [ ./modules/direnv.nix ];

  services.home-manager.autoExpire = {
    enable = true;
    timestamp = "-7 days";
    frequency = "weekly";
  };

  ######## programs ########
  programs.home-manager.enable = true;
  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.autojump = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.broot = {
    enable = true;
    settings.modal = true;
    enableZshIntegration = true;
  };

  programs.bat = {
    enable = true;
    syntaxes = {
      fennel = {
        src =
          let
            repo = pkgs.fetchFromGitHub {
              owner = "gbaptista";
              repo = "sublime-text-fennel";
              rev = "main";
              sha256 = "sha256-puHDk0xDvdOfNGOkuc4AqaE/fSNm5vVFqoaFkL1vXIY=";
            };
          in
          "${repo}/Fennel.sublime-syntax";
      };
    };
  };

  programs.htop = {
    enable = true;
    settings = {
      left_meters = [
        "LeftCPUs2"
        "Memory"
        "Swap"
      ];
      left_right = [
        "RightCPUs2"
        "Tasks"
        "LoadAverage"
        "Uptime"
      ];
      setshowProgramPath = false;
      treeView = true;
    };
  };
  programs.lazygit.enable = true;

  ######## home ########
  home.sessionVariables = {
    EDITOR = "nvim";
    TERMINAL = "xfce4-terminal";
    SUDO_ASKPASS = "lxqt-openssh-askpass";
    TMPDIR = "/home/vhs/Public/tmp";
  };

  home.username = "vhs";
  home.homeDirectory = "/home/vhs";

  ######## fonts ########
  fonts.fontconfig.enable = true;

  ######## services ########
  services.gnome-keyring.enable = true;
  services.gpg-agent.enable = true;

  ######### X11 ############
  services.gammastep = {
    enable = user.nightMode;
    dawnTime = "6:00-7:45";
    duskTime = "18:00-19:05";
    longitude = "59.3";
    latitude = "18.0";
    temperature.day = 4800;
    tray = true;
  };

  #IMPORTANT
  home.stateVersion = "20.09";
}
