{ self, ... }:

{
  flake.nixosModules.base-users =
    { pkgs, config, ... }:
    let
      inherit (config.nixconf) user;
    in
    {
      # The password hash (`mkpasswd -m yescrypt`) is in secrets/common.yaml.
      # Decrypted before users are created, as the password comes from it.
      sops.secrets.user-password = {
        sopsFile = ../../../secrets/common.yaml;
        neededForUsers = true;
      };

      users = {
        # Users and passwords come only from this config: `passwd` changes
        # and users added by hand are undone at the next rebuild.
        mutableUsers = false;

        users.${user} = {
          isNormalUser = true;
          hashedPasswordFile = config.sops.secrets.user-password.path;
          openssh.authorizedKeys.keys = config.nixconf.sshKeys;
          shell = pkgs.zsh;
          extraGroups = [
            "wheel"
            "video"
            "input"
            "dialout"
            "adbusers"
            "ydotool"
          ];
        };
      };
    };
}
