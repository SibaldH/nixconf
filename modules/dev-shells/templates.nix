# Per-project direnv hooks into the shells above:
#   nix flake init -t ~/nixconf#rust && direnv allow
{ lib, ... }:
let
  shells = {
    rust = "Rust (stable + cross targets)";
    arduino = "Arduino (arduino-cli, avrdude)";
    nix = "Nix + Lua";
    web = "JS/TS (node, pnpm, typescript)";
    typst = "Typst";
    cpp = "C/C++ (clang, cmake, meson)";
    python = "Python (uv, ruff, pyright)";
  };
in
{
  flake.templates = lib.mapAttrs (name: description: {
    path = ../../templates + "/${name}";
    description = "${description} devshell via direnv";
  }) shells;
}
