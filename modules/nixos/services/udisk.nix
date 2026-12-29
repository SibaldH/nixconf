{ ... }: {
  flake.nixosModules.services-udisk2 =
    { ... }:
    {
      services.udisks2.enable = true;
    };
}
