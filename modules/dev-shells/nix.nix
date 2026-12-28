{ ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      # Nix + Lua: everything needed to hack on this flake and the neovim config
      nixShell = {
        imports = [ (import ./_common.nix "nix") ];

        languages.nix.enable = true; # nixd, statix, deadnix, vulnix
        languages.lua = {
          enable = true; # lua-language-server
          package = pkgs.luajit; # matches neovim's runtime
        };

        packages = with pkgs; [
          nixfmt
          nix-tree
          nvd
          nix-output-monitor
          sops
          age
          stylua
        ];

        enterShell = ''
          echo "nix:  $(nix --version)"
          echo "nixd: $(nixd --version)"
        '';
      };
    in
    {
      devenv.shells.nix = nixShell;
      devenv.shells.default = nixShell;
    };
}
