{ self, ... }: {
  flake.nixosModules.services-uptime-kuma =
    {
      config,
      ...
    }:
    {
      services.uptime-kuma = {
        enable = true;
        settings = {
          HOST = "0.0.0.0"; # default is 127.0.0.1, only reachable from the server itself
          PORT = "3001";
        };
      };

      networking.firewall.allowedTCPPorts = [ 3001 ];
    };
}
