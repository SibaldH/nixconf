{ inputs, ... }:
{
  # Encrypted secrets in secrets/*.yaml, decrypted at activation into /run/secrets.
  # Each host decrypts with its own SSH host key; you edit with your YubiKeys.
  # Who can read which file is set in /.sops.yaml.
  flake.nixosModules.base-sops =
    { ... }:
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };
}
