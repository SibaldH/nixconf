{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    {
      packages.niri = inputs.wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        settings =
          let
            noctaliaExe = lib.getExe self'.packages.noctalia;
          in
          {
            spawn-at-startup = [
              (lib.getExe self'.packages.noctalia)
              "spotify"
              "proton-mail"
              "ferdium"
              "signal-desktop"
              # Named workspaces come first (1: music, 2: social), so land on the first dynamic one.
              [
                "niri"
                "msg"
                "action"
                "focus-workspace"
                "3"
              ]
            ];

            # Named workspaces always exist and sit before the dynamic ones.
            # The wrapper emits them alphabetically, which sets their order.
            workspaces = {
              "music" = _: { };
              "social" = _: { };
            };

            window-rules = [
              {
                matches = [ { app-id = "^spotify$"; } ];
                open-on-workspace = "music";
              }
              {
                matches = [
                  { app-id = "^proton-mail$"; }
                  { app-id = "^ferdium$"; }
                  { app-id = "^signal$"; }
                ];
                open-on-workspace = "social";
              }
              {
                matches = [
                  {
                    app-id = "^study-buddy$";
                    title = "^Quick note$";
                  }
                ];
                open-floating = true;
              }
            ];

            xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

            prefer-no-csd = _: { };

            outputs = {
              "eDP-1" = {
                mode = "2880x1920@120.000";
                scale = 2.0;
                position = _: {
                  props = {
                    x = 0;
                    y = 0;
                  };
                };
              };
              "Philips Consumer Electronics Company 27M1C5500V AU02337004359" = {
                mode = "2560x1440@119.998";
                scale = 1.0;
                position = _: {
                  props = {
                    x = 1440;
                    y = 0;
                  };
                };
              };
              "Philips Consumer Electronics Company 27M1C5500V AU02337004363" = {
                mode = "2560x1440@119.998";
                scale = 1.0;
                position = _: {
                  props = {
                    x = 1440;
                    y = 0;
                  };
                };
              };
            };

            input = {
              focus-follows-mouse = _: { };
              warp-mouse-to-focus = _: { };

              keyboard = {
                xkb = {
                  layout = "be";
                  options = "ctrl:nocaps,compose:rctrl";
                };
                repeat-rate = 40;
                repeat-delay = 250;
              };

              touchpad = {
                middle-emulation = _: { };
                natural-scroll = _: { };
                tap = _: { };
              };

              mouse = {
                accel-profile = "flat";
              };
            };

            switch-events = {
              lid-close = {
                spawn = [
                  "${noctaliaExe}"
                  "msg"
                  "session"
                  "lock-and-suspend"
                ];
              };
            };

            binds = {
              "Mod+Return" = _: {
                props.hotkey-overlay-title = "Open a Terminal: ${self'.packages.kitty.pname}";
                content.spawn = lib.getExe self'.packages.kitty;
              };
              "Mod+Shift+Slash" = _: { content.show-hotkey-overlay = _: { }; };
              "Mod+Space" = _: {
                props.hotkey-overlay-title = "Open Launcher";
                content.spawn-sh = "${noctaliaExe} msg panel-toggle launcher";
              };
              "Mod+E" = _: {
                props.hotkey-overlay-title = "Open Yazi";
                content.spawn = [
                  "${lib.getExe self'.packages.kitty}"
                  "--hold"
                  "${lib.getExe self'.packages.yazi}"
                ];
              };

              "Mod+B" = _: {
                props.hotkey-overlay-title = "App Launcher (which-key)";
                content.spawn = lib.getExe self'.packages.which-key-apps;
              };

              "Mod+N" = _: {
                props.hotkey-overlay-title = "Quick note";
                content.spawn = [
                  "study-buddy"
                  "note"
                ];
              };

              "Mod+Shift+Q" = _: {
                props.hotkey-overlay-title = "Lock screen";
                content.spawn-sh = "${noctaliaExe} msg session lock";
              };
              "Mod+Ctrl+Q" = _: {
                props.hotkey-overlay-title = "Toggle Session Menu";
                content.spawn-sh = "${noctaliaExe} msg panel-toggle session";
              };

              "Mod+V" = _: { content.spawn-sh = "${noctaliaExe} msg panel-toggle clipboard"; };
              "Mod+Q" = _: { content.close-window = _: { }; };
              "Mod+F" = _: { content.maximize-column = _: { }; };
              "Mod+G" = _: { content.fullscreen-window = _: { }; };
              "Mod+Shift+F" = _: { content.toggle-window-floating = _: { }; };
              "Mod+C" = _: { content.center-column = _: { }; };
              "Mod+Shift+E" = _: { content.quit = _: { }; };
              "Mod+O" = _: {
                props.repeat = false;
                content.toggle-overview = _: { };
              };
              "Mod+W" = _: { content.toggle-column-tabbed-display = _: { }; };

              "Print" = _: { content.screenshot = _: { }; };
              "Ctrl+Print" = _: { content.screenshot-screen = _: { }; };
              "Alt+Print" = _: { content.screenshot-window = _: { }; };
              # Copy code anywhere, then Shift+Print: it is replaced by an image of it.
              "Shift+Print" = _: {
                props.hotkey-overlay-title = "Code snippet from clipboard";
                content.spawn = [
                  (lib.getExe self'.packages.snip)
                  "-c"
                  "-N"
                ];
              };

              "Mod+H" = _: { content.focus-column-left = _: { }; };
              "Mod+L" = _: { content.focus-column-right = _: { }; };
              "Mod+K" = _: { content.focus-workspace-up = _: { }; };
              "Mod+J" = _: { content.focus-workspace-down = _: { }; };

              "Mod+Shift+H" = _: { content.move-column-left = _: { }; };
              "Mod+Shift+L" = _: { content.move-column-right = _: { }; };
              "Mod+Shift+K" = _: { content.move-column-to-workspace-up = _: { }; };
              "Mod+Shift+J" = _: { content.move-column-to-workspace-down = _: { }; };

              "Mod+Ctrl+H" = _: { content.focus-monitor-left = _: { }; };
              "Mod+Ctrl+L" = _: { content.focus-monitor-right = _: { }; };
              "Mod+Ctrl+K" = _: { content.focus-monitor-up = _: { }; };
              "Mod+Ctrl+J" = _: { content.focus-monitor-down = _: { }; };

              "Mod+Ctrl+Shift+H" = _: { content.move-column-to-monitor-left = _: { }; };
              "Mod+Ctrl+Shift+L" = _: { content.move-column-to-monitor-right = _: { }; };
              "Mod+Ctrl+Shift+K" = _: { content.move-column-to-monitor-up = _: { }; };
              "Mod+Ctrl+Shift+J" = _: { content.move-column-to-monitor-down = _: { }; };

              "Mod+1" = _: { content.focus-workspace = 1; };
              "Mod+2" = _: { content.focus-workspace = 2; };
              "Mod+3" = _: { content.focus-workspace = 3; };
              "Mod+4" = _: { content.focus-workspace = 4; };
              "Mod+5" = _: { content.focus-workspace = 5; };
              "Mod+6" = _: { content.focus-workspace = 6; };
              "Mod+7" = _: { content.focus-workspace = 7; };
              "Mod+8" = _: { content.focus-workspace = 8; };
              "Mod+9" = _: { content.focus-workspace = 9; };
              "Mod+0" = _: { content.focus-workspace = 10; };

              "Mod+Shift+1" = _: { content.move-column-to-workspace = 1; };
              "Mod+Shift+2" = _: { content.move-column-to-workspace = 2; };
              "Mod+Shift+3" = _: { content.move-column-to-workspace = 3; };
              "Mod+Shift+4" = _: { content.move-column-to-workspace = 4; };
              "Mod+Shift+5" = _: { content.move-column-to-workspace = 5; };
              "Mod+Shift+6" = _: { content.move-column-to-workspace = 6; };
              "Mod+Shift+7" = _: { content.move-column-to-workspace = 7; };
              "Mod+Shift+8" = _: { content.move-column-to-workspace = 8; };
              "Mod+Shift+9" = _: { content.move-column-to-workspace = 9; };
              "Mod+Shift+0" = _: { content.move-column-to-workspace = 10; };

              "XF86AudioRaiseVolume" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg volume-up";
              };
              "XF86AudioLowerVolume" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg volume-down";
              };
              "XF86AudioMute" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg volume-mute";
              };
              "XF86AudioMicMute" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg mic-mute";
              };

              "XF86AudioPlay" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg media toggle";
              };
              "XF86AudioStop" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg media stop";
              };
              "XF86AudioPrev" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg media previous";
              };
              "XF86AudioNext" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg media next";
              };

              "XF86MonBrightnessUp" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg brightness-up all 0.05";
              };

              "XF86MonBrightnessDown" = _: {
                props.allow-when-locked = true;
                content.spawn-sh = "${noctaliaExe} msg brightness-down all 0.05";
              };
            };
          };
      };
    };
}
