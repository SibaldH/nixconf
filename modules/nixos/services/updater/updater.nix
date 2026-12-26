{ self, ... }:
{
  # One-click update: http://<hostName>:3003 (also linked from the homepage).
  # Builds the latest commit of the GitHub repo and switches to it.
  flake.nixosModules.services-updater =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      flake = "github:SibaldH/nixconf";
      unit = "nixos-update.service";
      user = "nixos-updater";
      port = 3003;

      # The web page: a small Rust program, std only (src/main.rs).
      updater = pkgs.rustPlatform.buildRustPackage {
        pname = "nixos-updater";
        version = "0.1.0";
        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [
            ./Cargo.toml
            ./Cargo.lock
            ./src
          ];
        };
        cargoLock.lockFile = ./Cargo.lock;
        meta.mainProgram = "nixos-updater";
      };
    in
    {
      # Lets the page show which commit is deployed (`nixos-version --configuration-revision`).
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # The actual update, run as root. The same thing by hand: `systemctl start nixos-update`.
      systemd.services.nixos-update = {
        description = "Build and switch to the latest ${flake}";
        # Keep running when the switch it starts changes this unit.
        restartIfChanged = false;
        stopIfChanged = false;
        unitConfig.X-StopOnRemoval = false;
        path = with pkgs; [
          coreutils
          gnutar
          xz.bin
          gzip
          gitMinimal
          config.nix.package.out
          config.programs.ssh.package
        ];
        environment = config.nix.envVars // {
          inherit (config.environment.sessionVariables) NIX_PATH;
          HOME = "/root";
        };
        serviceConfig.Type = "oneshot";
        script = ''
          # --refresh: don't reuse a cached copy of the GitHub branch.
          ${config.system.build.nixos-rebuild}/bin/nixos-rebuild switch \
            --flake ${flake}#${config.nixconf.hostName} --refresh
        '';
      };

      # The web page, unprivileged; polkit lets it start only that one unit.
      users.users.${user} = {
        isSystemUser = true;
        group = user;
        extraGroups = [ "systemd-journal" ]; # read the update's log
      };
      users.groups.${user} = { };

      security.polkit.enable = true;
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.freedesktop.systemd1.manage-units" &&
              action.lookup("unit") == "${unit}" &&
              action.lookup("verb") == "start" &&
              subject.user == "${user}") {
            return polkit.Result.YES;
          }
        });
      '';

      systemd.services.nixos-updater-web = {
        description = "One-click update page on port ${toString port}";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        path = [
          config.systemd.package
          "/run/current-system/sw" # nixos-version of the running system
        ];
        environment = {
          UPDATE_UNIT = unit;
          UPDATE_FLAKE = flake;
          UPDATE_PORT = toString port;
        };
        serviceConfig = {
          ExecStart = lib.getExe updater;
          User = user;
          Group = user;
          Restart = "on-failure";
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
        };
      };

      # No login on the page, so only open it to Tailscale devices.
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ port ];
    };
}
