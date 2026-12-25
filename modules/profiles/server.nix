{ self, ... }:
{
  # Headless: profile-minimal without plymouth and bluetooth, plus SSH hardening.
  flake.nixosModules.profile-server =
    { pkgs, ... }:
    {
      imports = [
        ## base modules
        self.nixosModules.base-locales
        self.nixosModules.base-network
        self.nixosModules.base-nix
        self.nixosModules.base-settings
        self.nixosModules.base-users
        self.nixosModules.base-shell
        self.nixosModules.base-nh

        ## services
        self.nixosModules.services-openssh
        self.nixosModules.services-tailscale
        self.nixosModules.services-uptime-kuma
        self.nixosModules.services-nextcloud
        self.nixosModules.services-euro-office
        self.nixosModules.services-homepage
        self.nixosModules.services-spoolman
        self.nixosModules.services-website
        self.nixosModules.services-website-sftp
      ];

      # base-users sets a publicly known initialPassword, so SSH must be key-only.
      services.openssh.settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };

      environment.systemPackages = with pkgs; [
        curl
        wget
        git
        vim
        btop
        jq
      ];
    };
}
