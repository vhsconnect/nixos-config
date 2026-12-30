{ pkgs, ... }:
{
  ps = with pkgs; [
    lua54Packages.fennel
    clojure
    fennel-ls
    clojure-lsp
    gleam
    beam28Packages.erlang
    dart
    sqlite
    duckdb
    prettier
    git-absorb

    # claude push to speak dep
    sox

  ];

}
