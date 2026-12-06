{ pkgs, ... }:
{
  home.packages = with pkgs; [
    alacritty
    anki
    chromium
    flameshot
    gthumb
  ];
}
