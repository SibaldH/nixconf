{ ... }:
{
  flake.nixosModules.base-shell =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        eza # modern ls
        bat # modern cat
        ripgrep # modern grep (rg)
        fd # modern find
        fzf # fuzzy finder (Ctrl-R / Ctrl-T)
        nushell # keep it installed for `cmd | nu -c '...'` one-liners
        microfetch
      ];

      # Shared by bash and zsh
      environment.shellAliases = {
        ls = "eza --icons --group-directories-first";
        ll = "eza -la --icons --group-directories-first";
        lt = "eza --tree --icons";
        cat = "bat --paging=never";
        find = "fd";
        grep = "rg";
        cd = "z";
      };

      programs.starship.enable = true; # hooks into bash and zsh

      programs.zoxide.enable = true; # bash + zsh integration on by default

      # --- zsh (login shell, see users.nix) -------------------------------
      programs.zsh = {
        enable = true;
        histSize = 10000;
        # Keep nix-zsh-completions and system completions on fpath, but run
        # compinit ourselves: it has to come after zsh-completions is added
        # to fpath and before fzf-tab loads.
        enableCompletion = true;
        enableGlobalCompInit = false;

        # No ~/.zshrc: skip the zsh-newuser-install wizard
        shellInit = ''
          zsh-newuser-install() { :; }
        '';

        # zinit clones plugins into ~/.local/share/zinit on first start
        interactiveShellInit = ''
          source ${pkgs.zinit}/share/zinit/zinit.zsh

          # Extra completion definitions (blockf: zinit manages its fpath)
          zinit ice blockf
          zinit light zsh-users/zsh-completions

          autoload -Uz compinit && compinit
          zinit cdreplay -q

          # fzf-tab must load after compinit, before widget-wrapping plugins
          zinit light Aloxaf/fzf-tab
          zinit light zsh-users/zsh-autosuggestions
          zinit light zsh-users/zsh-syntax-highlighting # must be last

          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
          zstyle ':completion:*' menu no # let fzf-tab handle the menu
          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

          # fzf Ctrl-R / Ctrl-T / Alt-C (its Tab completion would clash with fzf-tab)
          source ${pkgs.fzf}/share/fzf/key-bindings.zsh

          bindkey -e
          bindkey '^[[A' history-search-backward
          bindkey '^[[B' history-search-forward

          microfetch
        '';
      };

      # --- bash (still used by root, nix-shell, scripts) ------------------
      programs.bash = {
        blesh.enable = true;
        completion.enable = true;
        interactiveShellInit = ''
          source ${pkgs.fzf}/share/fzf/key-bindings.bash
          source ${pkgs.fzf}/share/fzf/completion.bash

          microfetch
        '';
      };
    };
}
