{ self, ... }:

{
  flake.nixosModules.base-settings =
    { lib, config, ... }:
    {
      options.nixconf = {
        user = lib.mkOption {
          type = lib.types.str;
          description = "Main system username.";
        };

        fullName = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Full name of the main user.";
        };

        email = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Email address of the main user.";
        };

        hostName = lib.mkOption {
          type = lib.types.str;
          description = "Hostname for this machine.";
        };

        domain = lib.mkOption {
          type = lib.types.str;
          example = "example.com";
          description = "Public domain name of the website.";
        };

        tailnet = lib.mkOption {
          type = lib.types.str;
          example = "yak-bebop.ts.net";
          description = "Tailscale tailnet DNS name, used for HTTPS service addresses.";
        };

        sshKeys = lib.mkOption {
          type = lib.types.listOf lib.types.singleLineStr;
          default = [
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIGjeuKwziaxBWqm61zq8AVscZVR1PjC31I3KH5+bkzmiAAAABHNzaDo= sibald.hulselmans@protonmail.com"
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBSijHOhlukmFBWE9C+QC/uoqi/lK94ET3InHM3ekp7YAAAABHNzaDo= yubikey-green-github"
          ];
          description = ''
            The main user's SSH public keys, one per YubiKey. They may log in to
            every host and are trusted for git commit signatures.
          '';
        };

        gitName = lib.mkOption {
          type = lib.types.str;
          default = config.nixconf.fullName;
          defaultText = lib.literalExpression "config.nixconf.fullName";
          description = "Author name for git commits.";
        };

        sftpKeys = lib.mkOption {
          type = lib.types.listOf lib.types.singleLineStr;
          default = config.users.users.${config.nixconf.user}.openssh.authorizedKeys.keys;
          defaultText = lib.literalMD "the main user's own SSH keys";
          description = ''
            SSH public keys that may upload website files over SFTP.
            Setting this replaces the default, so list the main user's keys again to keep them.
          '';
        };
      };
    };
}
