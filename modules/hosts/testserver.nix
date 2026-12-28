{
  self,
  inputs,
  withSystem,
  ...
}:
{
  flake.nixosConfigurations.testserver = withSystem "x86_64-linux" (
    { self', inputs', ... }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit
          inputs
          inputs'
          self
          self'
          ;
      };

      modules = [
        self.nixosModules.profile-server
        inputs.disko.nixosModules.disko

        ./_testserver/hardware.nix
        ./_testserver/configuration.nix
        ./_testserver/disko.nix
      ];
    }
  );
}
