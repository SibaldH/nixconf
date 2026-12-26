{ self, ... }:

{
  flake.nixosModules.base-users =
    { pkgs, config, ... }:
    let
      inherit (config.nixconf) user;
    in
    {
      users = {
        # No password here, since this repository is public. On a new install, set
        # one before the first boot: nixos-enter --root /mnt -c 'passwd <user>'
        users.${user} = {
          isNormalUser = true;
          shell = pkgs.bash;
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
