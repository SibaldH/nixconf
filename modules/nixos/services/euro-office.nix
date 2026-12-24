{ self, ... }: {
  # Document server for Nextcloud. nixpkgs doesn't package it yet, so it runs
  # from the official container image.
  flake.nixosModules.services-euro-office =
    {
      pkgs,
      config,
      ...
    }:
    let
      fqdn = "${config.nixconf.hostName}.${config.nixconf.tailnet}";
      secrets = "/var/lib/euro-office-secrets";
      bridge = "10.88.0.1"; # the server, as seen from podman containers
    in
    {
      virtualisation.oci-containers = {
        backend = "podman";
        containers.euro-office = {
          image = "ghcr.io/euro-office/documentserver:v9.3.9";
          ports = [ "127.0.0.1:8082:80" ];
          environment = {
            JWT_ENABLED = "true";
            ALLOW_PRIVATE_IP_ADDRESS = "true"; # lets it fetch files from Nextcloud on this server
          };
          environmentFiles = [ "${secrets}/container.env" ];
        };
      };

      services.nextcloud = {
        extraApps = {
          inherit (config.services.nextcloud.package.packages.apps) eurooffice;
        };
        extraAppsEnable = true;
        appstoreEnable = true; # extraApps would turn the app store off

        settings = {
          trusted_domains = [ bridge ];
          eurooffice = {
            DocumentServerUrl = "https://${fqdn}:8443/"; # used by the browser
            DocumentServerInternalUrl = "http://127.0.0.1:8082/"; # Nextcloud -> Euro-Office
            StorageUrl = "http://${bridge}:8080/"; # Euro-Office -> Nextcloud
          };
        };
        secretFile = "${secrets}/nextcloud.json";
      };

      # Let containers reach Nextcloud's plain HTTP port.
      networking.firewall.interfaces.podman0.allowedTCPPorts = [ 8080 ];

      # Generates the shared secret once, so it never ends up in git or the nix store.
      systemd.services.euro-office-secrets = {
        description = "Generate the Euro-Office shared secret";
        before = [
          "nextcloud-setup.service"
          "phpfpm-nextcloud.service"
          "podman-euro-office.service"
        ];
        requiredBy = [
          "nextcloud-setup.service"
          "phpfpm-nextcloud.service"
          "podman-euro-office.service"
        ];
        path = [ pkgs.openssl ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          mkdir -p ${secrets}
          cd ${secrets}
          [ -s jwt ] || openssl rand -hex 32 > jwt
          jwt=$(< jwt)
          printf 'JWT_SECRET=%s\n' "$jwt" > container.env
          printf '{"eurooffice":{"jwt_secret":"%s"}}\n' "$jwt" > nextcloud.json
        '';
      };

      systemd.services.tailscale-serve-euro-office = {
        description = "Euro-Office on https://${fqdn}:8443";
        after = [
          "tailscaled.service"
          "tailscale-serve-nextcloud.service"
        ];
        wants = [ "tailscaled.service" ];
        wantedBy = [ "multi-user.target" ];
        startLimitIntervalSec = 0;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --bg --https=8443 http://127.0.0.1:8082";
          TimeoutStartSec = 60;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    };
}
