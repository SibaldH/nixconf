{ self, ... }: {
  flake.nixosModules.services-nextcloud =
    {
      pkgs,
      config,
      ...
    }:
    let
      fqdn = "${config.nixconf.hostName}.${config.nixconf.tailnet}";
    in
    {
      services.nextcloud = {
        enable = true;
        # Go up one major version at a time (35 -> 36), Nextcloud can't skip one.
        package = pkgs.nextcloud35;
        hostName = fqdn;
        https = true;

        database.createLocally = true;
        config.dbtype = "pgsql";
        configureRedis = true;
        maxUploadSize = "10G";

        settings = {
          overwriteprotocol = "https";
          trusted_proxies = [ "127.0.0.1" ]; # tailscale serve
          default_phone_region = "BE";
          maintenance_window_start = 1; # UTC
        };
      };

      # HTTPS is handled by tailscale serve, so nginx only speaks plain HTTP.
      # The port stays closed to the LAN.
      services.nginx.virtualHosts.${fqdn} = {
        default = true;
        listen = [
          {
            addr = "0.0.0.0";
            port = 8080;
          }
        ];
      };

      systemd.services.tailscale-serve-nextcloud = {
        description = "Nextcloud on https://${fqdn}";
        after = [ "tailscaled.service" ];
        wants = [ "tailscaled.service" ];
        wantedBy = [ "multi-user.target" ];
        startLimitIntervalSec = 0;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --bg --https=443 http://127.0.0.1:8080";
          TimeoutStartSec = 60;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    };
}
