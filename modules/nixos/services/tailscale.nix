{ self, ... }: {
  flake.nixosModules.services-tailscale =
    {
      pkgs,
      config,
      ...
    }:
    {
      services.tailscale = {
        enable = true;
        # Tailscale keeps the name a machine first joined with; this makes the
        # tailnet name (http://<hostName>, <hostName>.<tailnet>) follow nixconf.
        extraSetFlags = [ "--hostname=${config.nixconf.hostName}" ];
      };
    };
}
