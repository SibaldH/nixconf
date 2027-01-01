{ self, moduleWithSystem, ... }:

{
  flake.nixosModules.profile-workstation = moduleWithSystem (
    { self', inputs', ... }:

    { pkgs, lib, ... }:

    {
      imports = [
        self.nixosModules.profile-desktop
        self.nixosModules.desktop-kicad
        self.nixosModules.programs-claude
      ];

      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "spotify"
        ];

      environment.systemPackages = [
        self'.packages.kitty
        self'.packages.yazi
        self'.packages.neovim
        self'.packages.stremio
        self'.packages.lutris
        self'.packages.zathura
        self'.packages.kicad
        self'.packages.snip
        inputs'.study-buddy.packages.default

        pkgs.vlc
        pkgs.davinci-resolve
        pkgs.obs-studio
        # pkgs.libreoffice
        pkgs.euro-office-desktopeditors
        pkgs.signal-desktop
        pkgs.librewolf
        pkgs.ferdium
        pkgs.spotify
        pkgs.freecad
        # pkgs.zotero
        pkgs.mpv
        pkgs.orca-slicer
        pkgs.mixxx
        pkgs.prismlauncher

        pkgs.arduino-ide
        pkgs.tio

        pkgs.proton-pass
        pkgs.proton-pass-cli
        pkgs.protonmail-desktop
        pkgs.proton-authenticator

        pkgs.qbittorrent
        pkgs.tor-browser
      ];
    }
  );
}
