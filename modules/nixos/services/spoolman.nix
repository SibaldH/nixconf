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
        # Optional settings (these are the defaults):
        # listen = "127.0.0.1";   # only reachable from this laptop
        # port = 7912;
        # openFirewall = false;
        # environment = {
        #   SPOOLMAN_AUTOMATIC_BACKUP = "TRUE";
        # };
      };
    };
}
