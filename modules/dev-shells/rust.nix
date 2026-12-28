{ ... }:
{
  perSystem =
    { pkgs, lib, ... }:
    let
      mingw = pkgs.pkgsCross.mingwW64.stdenv.cc;
    in
    {
      devenv.shells.rust = {
        imports = [ (import ./_common.nix "rust") ];

        packages =
          with pkgs;
          [
            zig # backs cargo-zigbuild for macOS targets
            cargo-zigbuild
            cargo-nextest
            cargo-watch
            cargo-edit # cargo add/rm/upgrade/set-version
            cargo-expand
            bacon
          ]
          ++ lib.optional stdenv.isLinux mingw; # Windows cross linker (x86_64-w64-mingw32-gcc)

        languages.rust = {
          enable = true;
          channel = "stable";
          components = [
            "rustc"
            "cargo"
            "clippy"
            "rustfmt"
            "rust-src"
            "rust-analyzer"
          ];
          targets = [
            "x86_64-pc-windows-gnu"
            "x86_64-apple-darwin"
            "aarch64-apple-darwin"
          ];
          # host target only; cross targets keep their own linkers
          mold.enable = pkgs.stdenv.isLinux;
        };

        env = lib.optionalAttrs pkgs.stdenv.isLinux {
          CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER = "${mingw}/bin/x86_64-w64-mingw32-gcc";
        };

        enterShell = ''
          echo "rustc:         $(rustc --version)"
          echo "rust-analyzer: $(rust-analyzer --version)"
        '';
      };
    };
}
