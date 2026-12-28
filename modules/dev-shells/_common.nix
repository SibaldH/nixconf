# Shared devenv module for every shell in this folder.
# Ignored by import-tree (leading underscore); imported per shell with
#   imports = [ (import ./_common.nix "<name>") ];
name:
{ pkgs, lib, ... }:
{
  packages = with pkgs; [
    git
    just
    jq
    difftastic
  ];

  enterShell = lib.mkBefore ''
    echo "── devshell: ${name} ──"
  '';
}
