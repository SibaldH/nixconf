{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devenv.shells.arduino = {
        imports = [ (import ./_common.nix "arduino") ];

        packages = with pkgs; [
          arduino-cli
          arduino-language-server # wraps clangd for .ino files
          clang-tools # clangd
          avrdude
          picocom # serial monitor
        ];

        enterShell = ''
          echo "arduino-cli: $(arduino-cli version)"
        '';
      };
    };
}
