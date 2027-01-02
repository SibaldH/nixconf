{ ... }:
{
  # Outgoing SSH: host aliases and pinned host keys, in /etc/ssh/ssh_config.
  # A ~/.ssh/config is read first and wins, so remove it once this is live.
  # The ~/.ssh/id_ed25519_sk* files are only key handles: without the
  # YubiKey they are useless, so they stay on disk and out of the repo.
  flake.nixosModules.services-ssh-client =
    { ... }:
    let
      yubikeys = ''
        IdentityFile ~/.ssh/id_ed25519_sk
        IdentityFile ~/.ssh/id_ed25519_sk_green
        IdentitiesOnly yes
      '';
    in
    {
      programs.ssh = {
        extraConfig = ''
          Host github.com
            User git
          ${yubikeys}
          Host homeserver
            HostName 100.113.237.36
            User jay
          ${yubikeys}
          Host testserver
            HostName 100.120.141.6
            User jay
          ${yubikeys}
        '';

        knownHosts = {
          # Published at https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints
          "github.com".publicKey =
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
          homeserver = {
            extraHostNames = [ "100.113.237.36" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIru14ENR5TpBVysR/GeanARZwXYyfwQNYLm53Q9Dn8R";
          };
          testserver = {
            extraHostNames = [ "100.120.141.6" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINTIbqrFTaVTrRd6Wd20tjHBmfQwUmg/Rfs0dSmJwQAX";
          };
        };
      };
    };
}
