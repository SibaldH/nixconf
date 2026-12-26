{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      # FreeCAD 26.3 from https://github.com/NixOS/nixpkgs/pull/597281, which is
      # not merged yet. Only the recipe comes from the PR, the dependencies are
      # those of our own nixpkgs. FreeCAD itself is compiled locally.
      # Once nixpkgs ships 26.3 this uses pkgs.freecad by itself. Then this file
      # and the nixpkgs-freecad input can be removed.
      packages.freecad =
        if lib.versionAtLeast pkgs.freecad.version "26.3" then
          pkgs.freecad
        else
          pkgs.callPackage "${inputs.nixpkgs-freecad}/pkgs/by-name/fr/freecad/package.nix" { };
    };
}
