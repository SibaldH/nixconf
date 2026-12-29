{ ... }: {
  flake.nixosModules.base-network =
    {
      config,
      ...
    }:
    {
      networking = {
        hostName = config.nixconf.hostName;
        networkmanager.enable = true;
        firewall.allowedTCPPorts = [
          22
        ];
      };
      users.users.${config.nixconf.user}.extraGroups = [ "networkmanager" ];
    };
}
