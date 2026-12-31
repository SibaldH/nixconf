{ self, inputs, ... }:
let
  # Shared look for every which-key menu.
  style = {
    # font = "JetBrainsMono Nerd Font 12";
    # background = self.theme.base00;
    # color = self.theme.base06;
    # border = self.theme.base0F;
    separator = " ➜ ";
    border_width = 2;
    corner_r = 15;
    padding = 15;
    rows_per_column = 5;
    column_padding = 25;

    anchor = "bottom-right";
    margin_right = 0;
    margin_bottom = 5;
    margin_left = 5;
    margin_top = 0;
  };
in
{
  # mkWhichKey pkgs [ { key = "x"; desc = "..."; cmd = "..."; } ] -> package
  flake.mkWhichKey =
    pkgs: menu:
    inputs.wrapper-modules.wrappers.wlr-which-key.wrap {
      inherit pkgs;
      settings = style // {
        inherit menu;
      };
    };

  perSystem =
    { pkgs, ... }:
    {
      # Opened by Mod+B in niri; then press a single key (no Super) to launch.
      packages.which-key-apps = self.mkWhichKey pkgs [
        {
          key = "l";
          desc = "LibreWolf";
          cmd = "librewolf";
        }
        {
          key = "o";
          desc = "OrcaSlicer";
          cmd = "orca-slicer";
        }
        {
          key = "f";
          desc = "FreeCAD";
          cmd = "freecad";
        }
        {
          key = "k";
          desc = "KiCad";
          cmd = "kicad";
        }
        {
          key = "s";
          desc = "Study Buddy";
          cmd = "study-buddy";
        }
      ];
    };
}
