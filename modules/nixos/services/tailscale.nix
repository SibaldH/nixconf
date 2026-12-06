{ self, ... }: {
  flake.nixosModules.services-tailscale =
    {
      pkgs,
      config,
      ...
    }:
    {
      services.tailscale.enable = true;
    };
}
