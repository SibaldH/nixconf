{ self, ... }: {
  flake.nixosModules.services-openssh =
    {
      pkgs,
      config,
      ...
    }:
    {
      # Clients ssh in from kitty (TERM=xterm-kitty); without its terminfo
      # entry tput/ncurses fail and zsh plugins break on the remote side.
      environment.systemPackages = [ pkgs.kitty.terminfo ];

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };
    };
}
