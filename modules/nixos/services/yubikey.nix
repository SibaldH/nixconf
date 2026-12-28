{ self, input, ... }:

{
  flake.nixosModules.services-yubikey =
    {
      pkgs,
      config,
      ...
    }:
    {
      environment.systemPackages = with pkgs; [
        yubioath-flutter

        # Editing secrets/*.yaml: `sops secrets/<file>.yaml` decrypts with the YubiKey.
        sops
        age
        age-plugin-yubikey
        ssh-to-age
      ];

      # age-plugin-yubikey talks to the YubiKey's PIV applet through pcscd.
      services.pcscd.enable = true;

      # Desktop notification while the YubiKey waits for a touch (ssh, git
      # signing, sudo, sops...); it closes once touched.
      programs.yubikey-touch-detector = {
        enable = true;
        libnotify = true;
      };

      services.udev.packages = [ pkgs.yubikey-personalization ];

      services.udev.extraRules = ''
        ACTION=="remove",\
         ENV{ID_BUS}=="usb",\
         ENV{ID_MODEL_ID}=="0407",\
         ENV{ID_VENDOR_ID}=="1050",\
         ENV{ID_VENDOR}=="Yubico",\
         RUN+="${pkgs.systemd}/bin/loginctl lock-sessions"
      '';

      programs.gnupg.agent = {
        enable = true;
        enableSSHSupport = true;
      };
    };
}
