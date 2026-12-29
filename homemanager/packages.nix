{
  pkgs,
  inputs,
  lib,
  ...
}:

with builtins;
let
  inherit (import ./fonts.nix { }) fonts;
  inherit (import ./packages-small.nix { inherit pkgs; }) essential;
  firstAttrName = z: head (attrNames z);
in
with lib;
with lib.trivial;
with builtins;

{

  home.packages =
    with pkgs;
    [
      cron
      gnumake
      librespeed-cli
      tldr

      # fornatters
      nixpkgs-fmt
      prettier

      # rust
      cargo
      rustc

      # files
      yazi

      #bash
      shellcheck

      #git
      diff-so-fancy
      tig

      #audio/video
      ffmpeg
      yt-dlp
      scdl

      #sql
      litecli

      #utils
      zip
      lf
      killall
      tree
      ripgrep

      #misc
      gh
      gitea-cli

      # language servers
      bash-language-server
      pkgs.lua-language-server
      typescript-language-server
      pkgs.nil

    ]
    ++ essential
    ++ (map (f: nerd-fonts.${firstAttrName f}) fonts);
}
