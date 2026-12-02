{ self, moduleWithSystem, ... }:
{
  flake.nixosModules.desktop-kicad = moduleWithSystem (
    { self', ... }:
    { ... }:
    {
      # KiCadStepUp (FreeCAD) looks in /usr/share/kicad/3dmodels by default.
      # Point that at the 3D models of the KiCad we actually install.
      systemd.tmpfiles.rules = [
        "d /usr/share/kicad 0755 root root -"
        "L+ /usr/share/kicad/3dmodels - - - - ${self'.packages.kicad.libraries.packages3d}/share/kicad/3dmodels"
      ];
    }
  );
}
