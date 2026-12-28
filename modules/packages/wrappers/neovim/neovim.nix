{ inputs, ... }:
{
  perSystem =
    { system, self', ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (inputs.nixpkgs.lib.getName pkg) [
            "claude-code"
            "copilot-language-server"
          ];
      };
    in
    {
      packages.neovim = inputs.wrapper-modules.wrappers.neovim.wrap {
        inherit pkgs;

        # This directory is the neovim config (init.lua next to this file)
        settings.config_directory = ./.;

        # Startup plugins
        specs.general = with pkgs.vimPlugins; [
          catppuccin-nvim
          telescope-nvim
          telescope-ui-select-nvim # vim.ui.select (code actions, :ArduinoAttach) in telescope
          plenary-nvim # telescope dependency
          telescope-fzf-native-nvim
          vim-sleuth
          nvim-treesitter.withAllGrammars
          nvim-lspconfig
          oil-nvim
          fidget-nvim
          harpoon2
          mini-nvim
          conform-nvim
          claudecode-nvim
          neogit # git status / commit / push UI (lua/plugins/git.lua)
          diffview-nvim # side-by-side diffs and file history
        ];

        # Tools on PATH for this neovim only. They go after the existing PATH,
        # so a project's dev shell still wins.
        runtimePkgs = with pkgs; [
          # search (already had)
          ripgrep
          fd

          # Rust
          rust-analyzer
          cargo
          rustc
          clippy
          rustfmt
          stdenv.cc # linker for build scripts and proc macros

          # Nix
          nixd # or: nil
          nixfmt

          # Lua
          lua-language-server
          stylua

          # HTML / CSS / JSON
          vscode-langservers-extracted # html, css, json, eslint

          # JS / TS
          typescript-language-server
          # prettierd  # optional formatter;

          # Typst
          typst
          typstyle
          tinymist

          # C / C++ / Arduino (.ino) — primary Arduino workflow lives here
          # (lua/plugins/arduino.lua); arduino-ide (profiles/workstation.nix)
          # is only a GUI backup
          arduino-cli
          arduino-language-server # wraps clangd for .ino files
          clang-tools # provides clangd
          avrdude

          # AI
          copilot-language-server # inline suggestions
          claude-code # chat

          # Code snippet images (lua/plugins/snip.lua)
          self'.packages.snip
        ];

        # Available in lua via the generated info plugin
        # require(vim.g.nix_info_plugin_name)(nil, "info", "foo")
        info = { };
      };
    };
}
