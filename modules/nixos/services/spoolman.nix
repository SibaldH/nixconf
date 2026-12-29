{ ... }: {
  flake.nixosModules.services-spoolman =
    {
      config,
      ...
    }:
    {
      # sqlalchemy-cockroachdb 2.0.4 requires sqlalchemy <2.1, but nixpkgs ships 2.1.
      # Spoolman allows 2.1 and we use SQLite, so the CockroachDB driver is unused.
      # Remove once sqlalchemy-cockroachdb supports sqlalchemy 2.1 in nixpkgs.
      nixpkgs.overlays = [
        (_final: prev: {
          pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
            (_pyFinal: pyPrev: {
              sqlalchemy-cockroachdb = pyPrev.sqlalchemy-cockroachdb.overridePythonAttrs (old: {
                pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "sqlalchemy" ];
              });
            })
          ];
        })
      ];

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
