{ ... }:
{
  perSystem =
    { ... }:
    {
      devenv.shells.typst = {
        imports = [ (import ./_common.nix "typst") ];

        languages.typst.enable = true; # typst, typstyle, tinymist

        enterShell = ''
          echo "typst: $(typst --version)"
        '';
      };
    };
}
