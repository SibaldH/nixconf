{ self, ... }: {
  # Public static website: visitor -> Cloudflare -> tunnel -> Caddy.
  # The server connects out to Cloudflare, so no ports are opened.
  flake.nixosModules.services-website =
    {
      pkgs,
      config,
      ...
    }:
    let
      inherit (config.nixconf) domain;
      root = "/srv/website";
      port = 8081;
    in
    {
      services.caddy = {
        enable = true;
        # Cloudflare handles HTTPS, so Caddy only speaks plain HTTP on localhost.
        virtualHosts."http://${domain}:${toString port}" = {
          listenAddresses = [ "127.0.0.1" ];
          extraConfig = ''
            root * ${root}
            encode zstd gzip
            header X-Content-Type-Options nosniff

            # Never serve hidden files such as .git or .env
            @hidden path */.*
            error @hidden 404

            file_server
          '';
        };
        virtualHosts."http://www.${domain}:${toString port}" = {
          listenAddresses = [ "127.0.0.1" ];
          extraConfig = ''
            redir https://${domain}{uri} permanent
          '';
        };
      };

      # The tunnel's credentials JSON, in the host's secrets file.
      sops.secrets.cloudflared-credentials.restartUnits = [ "cloudflared-tunnel-homeserver.service" ];

      services.cloudflared = {
        enable = true;
        tunnels.homeserver = {
          credentialsFile = config.sops.secrets.cloudflared-credentials.path;
          # Only names listed here are public, everything else gets a 404.
          ingress = {
            ${domain} = "http://127.0.0.1:${toString port}";
            "www.${domain}" = "http://127.0.0.1:${toString port}";
          };
          default = "http_status:404";
        };
      };

      environment.systemPackages = [ pkgs.rsync ];
    };
}
