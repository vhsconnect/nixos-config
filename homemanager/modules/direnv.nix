{ inputs, pkgs, ... }:
{
  home.packages = [ inputs.iets.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = false;
    # iets's direnvrc redefines `use flake`; `use iets` is kept for existing .envrc files
    stdlib = builtins.readFile "${inputs.iets}/nix/direnvrc" + ''
      use_iets() { use_flake "$@"; }
    '';
  };
}
