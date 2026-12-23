{ self, ... }:
{
  flake.nixosModules.profile-desktop =
    { pkgs, ... }:
    {
      imports = [
        self.nixosModules.profile-cli

        self.nixosModules.base-nix-ld

        self.nixosModules.hardware-audio
        self.nixosModules.hardware-graphics

        self.nixosModules.desktop-fonts
        self.nixosModules.desktop-niri
        self.nixosModules.desktop-noctalia
        self.nixosModules.desktop-xdg
        self.nixosModules.desktop-virtualisation

        # services
        self.nixosModules.services-greetd
        self.nixosModules.services-pam
        self.nixosModules.services-upower
        self.nixosModules.services-nas
        self.nixosModules.services-udisk2
        self.nixosModules.services-printing
        self.nixosModules.services-tailscale
      ];

    };
}
