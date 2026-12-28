{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devenv.shells.python = {
        imports = [ (import ./_common.nix "python") ];

        languages.python = {
          enable = true; # pyright as LSP
          venv.enable = true; # auto-activated venv in .devenv/state/venv
          uv.enable = true;
        };

        packages = with pkgs; [
          ruff
          python3Packages.ipython
        ];

        enterShell = ''
          echo "python: $(python --version)"
          echo "uv:     $(uv --version)"
        '';
      };
    };
}
