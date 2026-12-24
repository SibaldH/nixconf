{ self, ... }: {
  flake.nixosModules.services-spoolman =
    {
      pkgs,
      config,
      ...
    }:
    {
      services.spoolman = {
        enable = true;
        listen = "0.0.0.0"; # default is 127.0.0.1, only reachable from the server itself
        environment = {
          SPOOLMAN_AUTOMATIC_BACKUP = "TRUE";
        };
      };

      # Spoolman has no login, so only open it to Tailscale devices.
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ config.services.spoolman.port ];
    };
}
