{
  self,
  inputs,
  withSystem,
  ...
}:
{
  flake.nixosConfigurations.homeserver = withSystem "x86_64-linux" (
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
        self.nixosModules.profile-homeserver
        inputs.disko.nixosModules.disko

        ./_homeserver/hardware.nix
        ./_homeserver/configuration.nix
        ./_homeserver/disko.nix
      ];
    }
  );
}
