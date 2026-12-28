{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devenv.shells.cpp = {
        imports = [ (import ./_common.nix "cpp") ];

        # clang-tools (clangd, clang-format), cmake, make, pkg-config,
        # gdb/lldb and valgrind where available. clangd is the LSP (matches
        # neovim), so devenv's default ccls is turned off.
        languages.c = {
          enable = true;
          lsp.enable = false;
        };
        languages.cplusplus = {
          enable = true;
          lsp.enable = false;
        };

        packages = with pkgs; [
          ninja
          meson
          bear # generates compile_commands.json for make-based projects
        ];

        enterShell = ''
          echo "clang:  $(clang --version | head -n1)"
          echo "cmake:  $(cmake --version | head -n1)"
        '';
      };
    };
}
