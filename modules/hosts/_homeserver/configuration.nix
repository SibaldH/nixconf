{ config, lib, ... }:
let
  # The network with the highest priority is tried first.
  # `secret` is the variable in secrets/homeserver.yaml that holds the password.
  wifi = {
    "NETGEAR53-5G" = {
      secret = "WIFI_5G";
      priority = 10;
    };
    "NETGEAR53" = {
      secret = "WIFI_24G";
      priority = 0;
    };
  };
in
{
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10; # /boot is 1G
    };
    efi.canTouchEfiVariables = true;
  };

  services.btrfs.autoScrub.enable = true; # monthly by default

  sops = {
    defaultSopsFile = ../../../secrets/homeserver.yaml;
    # "WIFI_5G='...'" and "WIFI_24G='...'", one per line.
    secrets.wifi-env.restartUnits = [ "NetworkManager-ensure-profiles.service" ];
  };

  networking.networkmanager = {
    wifi.powersave = false; # adds latency, and a server is always plugged in

    ensureProfiles = {
      environmentFiles = [ config.sops.secrets.wifi-env.path ];
      profiles = lib.mapAttrs (ssid: network: {
        connection = {
          id = ssid;
          type = "wifi";
          autoconnect-priority = network.priority;
        };
        wifi = {
          inherit ssid;
          mode = "infrastructure";
        };
        wifi-security = {
          key-mgmt = "wpa-psk";
          psk = "$" + network.secret;
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      }) wifi;
    };
  };

  nixconf = {
    user = "jay";
    hostName = "homeserver";
    tailnet = "tail928606.ts.net";
  };
}
