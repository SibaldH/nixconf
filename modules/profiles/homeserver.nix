{ self, ... }:
{
  # Headless, for the mini PC at home: profile-server without Forgejo and the website.
  flake.nixosModules.profile-homeserver =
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
        self.nixosModules.base-sops

        ## services
        self.nixosModules.services-openssh
        self.nixosModules.services-tailscale
        self.nixosModules.services-uptime-kuma
        self.nixosModules.services-nextcloud
        self.nixosModules.services-euro-office
        self.nixosModules.services-homepage
        self.nixosModules.services-spoolman
        self.nixosModules.services-updater
      ];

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
