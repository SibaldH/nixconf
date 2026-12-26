{ self, ... }: {
  # SFTP access to the website files, for the keys in nixconf.sftpKeys.
  # The main user uploads through this account too, so all files have one owner.
  # This account only sees /srv and can't run commands or reach other services.
  flake.nixosModules.services-website-sftp =
    {
      lib,
      config,
      ...
    }:
    let
      root = "/srv/website";
      account = "frontend";
    in
    {
      users.groups.${account} = { };
      users.users.${account} = {
        isSystemUser = true;
        group = account;
        openssh.authorizedKeys.keys = config.nixconf.sftpKeys;
      };

      systemd.tmpfiles.settings."10-website".${root} = {
        d = {
          user = account;
          group = account;
          mode = "0755";
        };
        # Also take over files that were uploaded by someone else.
        Z = {
          user = account;
          group = account;
        };
      };

      # -d is the start folder, -P blocks links that could make Caddy
      # publish files from elsewhere on the server.
      services.openssh.extraConfig = lib.mkAfter ''
        Match User ${account}
          ChrootDirectory /srv
          ForceCommand internal-sftp -d /website -u 0022 -P symlink,hardlink
          DisableForwarding yes
          PermitTTY no
          PermitTunnel no
        Match all
      '';
    };
}
