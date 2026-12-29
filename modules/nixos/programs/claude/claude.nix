{ ... }:
{
  # Global Claude Code instructions, linked to ~/.claude/CLAUDE.md.
  # Edit global.md here, not the link: it points into the read-only Nix store.
  flake.nixosModules.programs-claude =
    { config, ... }:
    let
      inherit (config.nixconf) user;
      inherit (config.users.users.${user}) home group;
    in
    {
      systemd.tmpfiles.settings."10-claude" = {
        "${home}/.claude".d = {
          inherit user group;
          mode = "0700";
        };
        # L+ replaces a CLAUDE.md that is already there.
        "${home}/.claude/CLAUDE.md"."L+" = {
          inherit user group;
          argument = "${./global.md}";
        };
      };
    };
}
