inputs:
let
  user = (import ../user.nix).mpu4;
  otherHosts = import ../user.nix;
  packagesSmall = import ../homemanager/packages-small.nix;
  desktopEnvironments =
    if user.usei3 then
      [
        ../desktop/i3.nix
        ../systemConfiguration/x11Desktop.nix
        # ../desktop/gnome.nix
      ]
    else
      [
        ../systemConfiguration/waylandDesktop.nix
        #  ../systemConfiguration/niriDesktop.nix
      ];
  system = "x86_64-linux";
  bbrf = {
    services.bbrf-radio = {
      enable = true;
      withNginxProxy = true;
      radioBroadcast = "none";
      node = "hub";
      role = "hub";
      enableApiAccess = true;
      port = 4882;

    };
  };
  gitea = {
    gitea = {
      enable = true;
      host = user.ip;
      port = 3340;
      domain = user.giteaDomain;
      stateDir = "/var/lib/gitea";
      openFirewall = true;
      allowRegistration = false;
      ssh = {
        builtinServer = false;
        port = 2222;
      };
    };
  };
in
{
  inherit system;
  specialArgs = {
    inherit inputs;
    inherit system;
    inherit user;
    inherit otherHosts;
  };
  modules = [
    inputs.home-manager.nixosModules.home-manager
    inputs.sops-nix.nixosModules.sops
    inputs.bbrf.nixosModules.bbrf

    ../configuration.nix
    ../systemConfiguration/syncthing/syncthing.nix
    ../systemConfiguration/anki.nix
    ../systemConfiguration/docker.nix
    ../systemConfiguration/nosleep.nix
    ../systemConfiguration/gitDaemon.nix
    ../modules/icecast.nix

    ../modules/radio/bbrf.nix
    bbrf

    ../modules/gitea.nix
    gitea

    (
      { config, ... }:
      {
        imports = [

          (../. + "/hardware/${user.host}" + "/hardware-configuration.nix")
        ];

        services.resolved.enable = true;
        system.stateVersion = "26.05";
      }

    )
    {
      home-manager.useUserPackages = true;
      home-manager.users.vhs = import ../homemanager/home.nix;
      home-manager.extraSpecialArgs = {
        inherit inputs;
        inherit user;
        inherit system;
        _imports = [
          ../homemanager/zsh.nix
          ../homemanager/mimeappsList.nix
          ../homemanager/vim/vim.nix
          ../homemanager/modules/dunst.home.nix
          ../homemanager/modules/rofi.home.nix
          ../homemanager/modules/git.nix
          ../homemanager/scripts/scripts.nix
          ../homemanager/scripts/templates.nix
          (
            { pkgs, ... }:
            {
              home.packages =
                with pkgs;
                [
                  nerd-fonts.fira-code
                  anki
                  kdePackages.kdeconnect-kde
                ]
                ++ (packagesSmall pkgs).essential;

            }
          )
        ]
        ++ (
          if user.usei3 then
            [
              ../homemanager/i3/i3blocks.home.nix
              ../homemanager/i3/i3.home.nix
            ]
          else
            [ ../homemanager/wayland/wayland.nix ]
        );
      };
    }
  ]
  ++ desktopEnvironments;
}
