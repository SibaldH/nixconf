{ inputs, ... }:
{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      noctaliaPkg = inputs.noctalia.packages.${system}.default;

      settings = lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./noctalia.toml)) {
        # An explicit list replaces the defaults, so keep official and community.
        plugins.source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
          }
          {
            name = "study-buddy";
            kind = "path";
            location = "${inputs.study-buddy}/noctalia";
          }
        ];
      };
      configToml = (pkgs.formats.toml { }).generate "config.toml" settings;
      configDir = pkgs.runCommand "noctalia-config-dir" { } ''
        mkdir -p $out/noctalia
        cp ${configToml} $out/noctalia/config.toml
      '';
    in
    {
      packages.noctalia = inputs.wrapper-modules.lib.wrapPackage {
        inherit pkgs;
        package = noctaliaPkg;
        env.NOCTALIA_CONFIG_HOME = "${configDir}";
      };
    };
}
