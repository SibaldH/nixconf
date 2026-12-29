{ ... }:

{
  flake.nixosModules.services-upower =
    { ... }:
    {
      services.upower.enable = true;
    };
}
