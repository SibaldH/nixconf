{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devenv.shells.web = {
        imports = [ (import ./_common.nix "web") ];

        languages.javascript = {
          enable = true;
          package = pkgs.nodejs_22; # LTS
          npm.enable = true;
          pnpm.enable = true;
        };
        languages.typescript.enable = true; # tsc + typescript-language-server

        packages = with pkgs; [
          vscode-langservers-extracted # html, css, json, eslint
          prettierd
        ];

        enterShell = ''
          echo "node: $(node --version)"
          echo "pnpm: $(pnpm --version)"
          echo "tsc:  $(tsc --version)"
        '';
      };
    };
}
