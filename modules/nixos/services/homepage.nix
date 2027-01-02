{ ... }: {
  # Start page with links to everything on this server: http://<hostName>
  flake.nixosModules.services-homepage =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (config) services;
      inherit (config.nixconf) hostName;
      fqdn = "${hostName}.${config.nixconf.tailnet}";
      port = 3002;
    in
    {
      services.homepage-dashboard = {
        enable = true;
        listenPort = port;
        allowedHosts = "${hostName},${fqdn}";

        settings = {
          title = hostName;
          headerStyle = "clean";
          statusStyle = "dot";
        };

        widgets = [
          {
            resources = {
              cpu = true;
              memory = true;
              disk = "/";
            };
          }
          {
            search = {
              provider = "duckduckgo";
              target = "_blank";
            };
          }
        ];

        # href is opened by the browser, siteMonitor is checked from the server.
        # Only services enabled on this host get a link.
        services = [
          {
            "Apps" =
              lib.optional services.nextcloud.enable {
                "Nextcloud" = {
                  icon = "nextcloud.png";
                  href = "https://${fqdn}";
                  description = "Files and documents";
                  siteMonitor = "http://127.0.0.1:8080/status.php";
                };
              }
              ++ lib.optional services.forgejo.enable {
                "Forgejo" = {
                  icon = "forgejo.png";
                  href = "https://${fqdn}:3443";
                  description = "Git repositories";
                  siteMonitor = "http://127.0.0.1:3000/api/healthz";
                };
              }
              ++ lib.optional services.spoolman.enable {
                "Spoolman" = {
                  icon = "spoolman.png";
                  href = "http://${hostName}:7912";
                  description = "3D printer filament";
                  siteMonitor = "http://127.0.0.1:7912/api/v1/health";
                };
              }
              ++ lib.optional services.caddy.enable {
                "Website" = {
                  icon = "caddy.png";
                  href = "https://${config.nixconf.domain}";
                  description = "Public website";
                  siteMonitor = "https://${config.nixconf.domain}";
                };
              };
          }
          {
            "System" =
              lib.optional services.uptime-kuma.enable {
                "Uptime Kuma" = {
                  icon = "uptime-kuma.png";
                  href = "http://${hostName}:3001";
                  description = "Monitoring";
                  siteMonitor = "http://127.0.0.1:3001";
                };
              }
              ++ lib.optional (config.systemd.services ? nixos-updater-web) {
                "Update server" = {
                  icon = "nixos.png";
                  href = "http://${hostName}:3003";
                  description = "Pull the latest config, build and switch";
                  widget = {
                    type = "customapi";
                    url = "http://127.0.0.1:3003/status.json";
                    refreshInterval = 10000;
                    mappings = [
                      {
                        field = "state";
                        label = "Last update";
                      }
                      {
                        field = "revision";
                        label = "Commit";
                      }
                    ];
                  };
                };
              }
              ++ [
                {
                  "Tailscale" = {
                    icon = "tailscale.png";
                    href = "https://login.tailscale.com/admin/machines";
                    description = "Devices and network";
                  };
                }
              ];
          }
        ];
      };

      # Plain HTTP so the short name works; Tailscale encrypts the traffic.
      systemd.services.tailscale-serve-homepage = {
        description = "Homepage on http://${hostName}";
        after = [
          "tailscaled.service"
          "tailscale-serve-nextcloud.service"
          "tailscale-serve-euro-office.service"
          "tailscale-serve-forgejo.service"
        ];
        wants = [ "tailscaled.service" ];
        wantedBy = [ "multi-user.target" ];
        startLimitIntervalSec = 0;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --bg --http=80 http://127.0.0.1:${toString port}";
          TimeoutStartSec = 60;
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    };
}
