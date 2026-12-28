{ self, ... }:
{
  # System-wide git identity and SSH commit signing with the YubiKey.
  # ~/.gitconfig is read after /etc/gitconfig and wins, so trim it once this is live.
  flake.nixosModules.base-git =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.nixconf) user email sshKeys;
      home = config.users.users.${user}.home;

      # One key handle per YubiKey; the first one plugged in signs.
      yubikeyHandles = [
        "${home}/.ssh/id_ed25519_sk_green.pub" # green
        "${home}/.ssh/id_ed25519_sk.pub" # blue
      ];

      # git allows a single user.signingkey, so this stands in for ssh-keygen:
      # for `-Y sign` it ignores git's -f and tries each YubiKey's handle in turn
      # (an absent key fails at once). Everything else, like verify, passes through.
      sshSign = pkgs.writeShellApplication {
        name = "ssh-sign-yubikey";
        runtimeInputs = [ config.programs.ssh.package ];
        text = ''
          if [ "''${1-}" != "-Y" ] || [ "''${2-}" != "sign" ]; then
            exec ssh-keygen "$@"
          fi
          args=()
          while [ $# -gt 0 ]; do
            if [ "$1" = "-f" ]; then shift 2; continue; fi
            args+=("$1"); shift
          done
          for key in ${lib.escapeShellArgs yubikeyHandles}; do
            [ -e "$key" ] || continue
            ssh-keygen -f "$key" "''${args[@]}" && exit 0
          done
          echo "ssh-sign-yubikey: no YubiKey could sign; is one plugged in?" >&2
          exit 1
        '';
      };
    in
    {
      # Who may sign commits: git verifies signatures against this list.
      environment.etc."ssh/allowed_signers".text = lib.concatMapStrings (
        key: "${email} ${key}\n"
      ) sshKeys;

      programs.git = {
        enable = true;
        config = {
          user = {
            name = config.nixconf.gitName;
            inherit email;
            # Required by git, but ssh-sign-yubikey picks the actual key.
            signingkey = lib.head yubikeyHandles;
          };
          gpg = {
            format = "ssh";
            ssh = {
              program = lib.getExe sshSign;
              allowedSignersFile = "/etc/ssh/allowed_signers";
            };
          };
          commit.gpgsign = true;
          tag.gpgsign = true;
          init.defaultBranch = "main";
          pull.rebase = true;
        };
      };
    };
}
