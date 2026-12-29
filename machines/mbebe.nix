inputs:
let
  user = (import ../user.nix).mbebe;
  otherHosts = import ../user.nix;
  packagesDev = import ../homemanager/packages-dev.nix;
  desktopEnvironments =
    if user.usei3 then
      [
        ../desktop/i3.nix
        ../systemConfiguration/x11Desktop.nix
      ]
    else
      [
        ../systemConfiguration/waylandDesktop.nix
        #../systemConfiguration/niriDesktop.nix
      ];
  system = "x86_64-linux";
  bbrf = {
    services.bbrf-radio = {
      enable = true;
      withNginxProxy = false;
      radioBroadcast = user.alwaysOnRadioStation;
      node = "ingest";
      role = "ingest";
      enableApiAccess = false;
    };
  };
  homemanagerDesktopImports =
    if user.usei3 then
      [
        ../homemanager/i3/i3.home.nix
        ../homemanager/i3/i3blocks.home.nix
      ]
    else
      [
        ../homemanager/wayland/wayland.nix
      ];
in
{
  specialArgs = {
    inherit inputs;
    inherit user;
    inherit otherHosts;
    inherit system;
  };
  modules = [
    ../configuration.nix
    ../modules/radio/bbrf.nix
    ../modules/githubNotify.nix
    ../modules/nethogs.nix
    ../modules/y3m.nix
    ../modules/agentSessions.nix
    ../modules/publicWifi.nix
    ../systemConfiguration/docker.nix
    #../systemConfiguration/printing.nix
    ../systemConfiguration/syncthing/syncthing.nix
    #../systemConfiguration/libVirt.nix
    # ../systemConfiguration/elf.nix
    ../systemConfiguration/tailscale.nix
    ../systemConfiguration/nosleep.nix
    ../systemConfiguration/kanata.nix
    # ../systemConfiguration/sentinelone.nix
    # ../systemConfiguration/fintech.nix
    bbrf

    (
      { pkgs, ... }:
      {
        imports = [

          (../. + "/hardware/${user.host}" + "/hardware-configuration.nix")
        ];

        services.y3m.enable = true;

        services.agent-sessions-save = {
          enable = true;
          user = "vhs";
        };

        services.github-notify = {
          enable = true;
          user = "vhs";
        };
        services.nethogs-exporter = {
          enable = true;
          refreshSeconds = 5;
        };

        programs.thunderbird.enable = true;
        system.stateVersion = "20.09";
      }
    )

    inputs.bbrf.nixosModules.bbrf
    inputs.iets.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    inputs.sops-nix.nixosModules.sops
    {
      home-manager.useUserPackages = true;
      home-manager.useGlobalPkgs = false;
      home-manager.backupFileExtension = "backup";
      home-manager.users.vhs = import ../homemanager/home.nix;
      home-manager.users.office = import ../homemanager/work.nix;
      home-manager.extraSpecialArgs = {
        inherit inputs;
        inherit user;
        inherit system;
        _imports = [
          ../homemanager/packages.nix
          ../homemanager/guiPackages.nix
          ../homemanager/workPackages.nix
          ../homemanager/linuxPackages.nix
          ../homemanager/themePackages.nix
          ../homemanager/zsh.nix
          ../homemanager/mimeappsList.nix
          ../homemanager/vim/vim.nix
          ../homemanager/i3/i3blocks.home.nix
          ../homemanager/i3/i3.home.nix
          ../homemanager/modules/dunst.home.nix
          ../homemanager/modules/rofi.home.nix
          ../homemanager/atuin.nix
          ../homemanager/modules/git.nix
          ../homemanager/modules/xScreensaver.nix
          ../homemanager/scripts/scripts.nix
          ../homemanager/scripts/templates.nix
          # ../homemanager/easyeffects.nix
          ../homemanager/eq.nix
          ../homemanager/modules/tmux.nix
          ../homemanager/homeFiles.nix
          (
            { pkgs, ... }:
            {
              home.packages = (packagesDev pkgs).ps ++ [
                pkgs.sublime-merge
                pkgs.obsidian
                pkgs.claude-code
              ];
            }
          )
        ]
        ++ (if user.withgtk then [ ../homemanager/modules/gtk3.nix ] else [ ])
        ++ homemanagerDesktopImports;
      };
    }
  ]
  ++ desktopEnvironments;
}
