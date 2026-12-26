{ self, ... }: {
  # Git hosting, only reachable over Tailscale: https://<fqdn>:3443
  # Git over SSH goes through the system sshd as the forgejo user.
  flake.nixosModules.services-forgejo =
    {
      pkgs,
      config,
      ...
    }:
    let
      fqdn = "${config.nixconf.hostName}.${config.nixconf.tailnet}";
      port = 3000;
      httpsPort = 3443;
      cfg = config.services.forgejo;
    in
    {
      services.forgejo = {
        enable = true;
        database.type = "postgres"; # shares the PostgreSQL server with Nextcloud
        lfs.enable = true;

        settings = {
          DEFAULT.APP_NAME = "Forgejo";
          server = {
            DOMAIN = fqdn;
            ROOT_URL = "https://${fqdn}:${toString httpsPort}/";
            # HTTPS is handled by tailscale serve, so Forgejo only speaks plain HTTP on localhost.
            HTTP_ADDR = "127.0.0.1";
            HTTP_PORT = port;
            SSH_DOMAIN = fqdn;
          };
          service.DISABLE_REGISTRATION = true; # make accounts with `forgejo admin user create`
          session.COOKIE_SECURE = true;
          security.REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.1/8,::1/128";
        };
      };

      # `forgejo` on the command line, run as the right user with the right config.
      environment.systemPackages = [
        (pkgs.writeShellScriptBin "forgejo" ''
          exec sudo -u ${cfg.user} \
            GITEA_WORK_DIR=${cfg.stateDir} \
            ${cfg.package}/bin/forgejo --config ${cfg.customDir}/conf/app.ini "$@"
        '')
      ];

      systemd.services.tailscale-serve-forgejo = {
        description = "Forgejo on https://${fqdn}:${toString httpsPort}";
        after = [
          "tailscaled.service"
          "tailscale-serve-nextcloud.service"
          "tailscale-serve-euro-office.service"
        ];
        wants = [ "tailscaled.service" ];
        wantedBy = [ "multi-user.target" ];
        startLimitIntervalSec = 0;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --bg --https=${toString httpsPort} http://127.0.0.1:${toString port}";
          TimeoutStartSec = 60;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    };
}
