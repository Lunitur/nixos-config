{ ... }:
{
  flake.nixosModules.desktop-umbriel = { lib, ... }: {
    programs.umbriel.enable = true;
    services.displayManager.defaultSession = lib.mkDefault "umbriel";
  };

  flake.homeModules.desktop-umbriel =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      theme = config.theme.colors;
      host = osConfig.networking.hostName;
      bindOnce = action: {
        inherit action;
        repeat = false;
      };
      spawn = command: bindOnce "spawn ${command}";
      screenshot = mode: spawn "noctalia msg screenshot-${mode} --save-to-file --copy-to-clipboard";
      workspaceBinds = lib.listToAttrs (
        lib.concatMap (
          index:
          let
            number = toString index;
            key = if index == 10 then "0" else number;
          in
          [
            (lib.nameValuePair "Mod+${key}" (bindOnce "workspace-switch ${number}"))
            (lib.nameValuePair "Mod+Shift+${key}" (bindOnce "window-move-to-workspace ${number}"))
          ]
        ) (lib.range 1 10)
      );
      externalDisplay = {
        mode = "1920x1080@143.855";
        position = [
          0
          (-1080)
        ];
      };
    in
    {
      xdg.configFile."umbriel/config.toml".source = (pkgs.formats.toml { }).generate "umbriel.toml" {
        general = {
          mod_key = "Super";
          show_cheatsheet = false;
          autostart = [
            "signal-desktop --start-in-tray"
            "element-desktop"
            "steam -silent"
            "wl-paste --type text --watch cliphist store"
            "wl-paste --type image --watch cliphist store"
          ]
          ++ lib.optional (host == "victus") "${pkgs.argyllcms}/bin/dispwin /etc/color-profile.icm";
        };

        environment = {
          NIXOS_OZONE_WL = "1";
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
        };

        input = {
          keyboard = {
            layout = "hr";
            variant = "us";
            options = "caps:escape";
          };
          touchpad = {
            natural_scroll = true;
            tap = true;
            disable_while_typing = true;
            sensitivity = 0.3;
          };
        };

        output = {
          DP-1 = externalDisplay;
          DP-2 =
            if host == "centaur" then
              {
                mode = "3440x1440@180";
                position = [
                  0
                  (-1080)
                ];
              }
            else
              externalDisplay;
          DSI-1 = {
            mode = "1200x1920@50.002";
            position = [
              0
              0
            ];
            transform = "270";
          };
          HDMI-A-1.enabled = false;
          eDP-1 = {
            position = [
              0
              0
            ];
            mode = if host == "cerberus" then "2880x1800@60.001" else "1920x1080@144.005";
            scale = if host == "cerberus" then 1.5 else 1.0;
          };
        };

        layout = {
          mode = "scrolling";
          gap = 4;
          scrolling = {
            default_extent_fraction = 0.5;
            center_underfull_strip = false;
          };
        };

        appearance = {
          prefer_no_csd = true;
          border_width = 2;
          outer_border_width = 1;
          corner_radius = 12;
          shadow.enabled = false;
        };

        colors = {
          border = {
            focused = "#${theme.primary-pale}";
            unfocused = "#${theme.grey-dark}";
            outer = "#${theme.mantle}";
          };
          tab_bar = {
            background = "#${theme.mantle}";
            text = "#${theme.highlight}";
            active = "#${theme.primary-pale}";
            active_text = "#${theme.background}";
            active_unfocused = "#${theme.grey-dark}";
            active_unfocused_text = "#${theme.text}";
          };
        };

        window_rule = [
          {
            match.app_id = "^at[.]yrlf[.]wl_mirror$";
            corner_radius = 0;
          }
          {
            match.app_id = [
              "^gemini-chat$"
              "^chrome-gemini[.]google[.]com__-Default$"
            ];
            default_floating = true;
            default_floating_size = {
              width = 0.5;
              height = 0.8;
            };
          }
        ]
        ++ lib.optional (host == "minibook") {
          match = {
            app_id = "^org[.]pwmt[.]zathura$";
            layout = "scrolling";
            is_alone = true;
          };
          default_maximize = true;
        };

        workspace = [ { name = "emacs-scratchpad"; } ];
        scratchpad = [
          {
            name = "tools";
            proportional_size = true;
          }
        ];

        keybinds = {
          "Mod+Ctrl+W" = spawn "noctalia msg nightlight-toggle";
          "Mod+G" =
            spawn "footclient -D ${config.home.homeDirectory}/nixos -a gemini-chat gemini -m gemini-3-flash-preview";
          "Mod+Shift+G" = spawn "gemini-webapp";
          "Mod+B" = spawn (
            "nu -c "
            + lib.escapeShellArg "cd ~/Nextcloud; ls skripte/**/* | append (ls books/**/*) | append (ls ostalo) | append (ls cheatsheets) | where type == file | $in.name | str join (char nl) | fuzzel -d | if ($in | is-not-empty) {zathura $in}"
          );

          "Mod+X" = spawn (
            "nu -c "
            + lib.escapeShellArg "cd ~/Nextcloud; ls skripte/**/* | append (ls books/**/*) | append (ls ostalo/**/*) | append (ls cheatsheets/**/*) | where type == file | $in.name | str join \"\\n\" | fuzzel -d | if ($in | is-not-empty) {firefox $in}"
          );

          "Mod+Tab" = bindOnce "overview-toggle";
          "Ctrl+Alt+Delete" = bindOnce "session-quit";
          "Mod+S" = screenshot "region";
          "Mod+Shift+S" = screenshot "annotate";
          "Mod+Ctrl+S" = screenshot "fullscreen";
          "Mod+Alt+S" = screenshot "window";

          "Mod+J" = "workspace-next";
          "Mod+K" = "workspace-previous";
          "Mod+Ctrl+J" = "column-move-to-workspace-next";
          "Mod+Ctrl+K" = "column-move-to-workspace-previous";
          "Mod+Ctrl+R" = bindOnce "workspace-set-layout toggle";
          "Mod+Home" = "column-focus-first";
          "Mod+End" = "column-focus-last";
          "Mod+Ctrl+Home" = "column-move-to-first";
          "Mod+Ctrl+End" = "column-move-to-last";

          "Mod+Shift+H" = bindOnce "output-focus-left";
          "Mod+Shift+J" = bindOnce "output-focus-down";
          "Mod+Shift+K" = bindOnce "output-focus-up";
          "Mod+Shift+L" = bindOnce "output-focus-right";
          "Mod+Shift+Ctrl+H" = bindOnce "column-move-to-output-left";
          "Mod+Shift+Ctrl+J" = bindOnce "column-move-to-output-down";
          "Mod+Shift+Ctrl+K" = bindOnce "column-move-to-output-up";
          "Mod+Shift+Ctrl+L" = bindOnce "column-move-to-output-right";
          "Mod+Ctrl+H" = "column-move-left";
          "Mod+Ctrl+L" = "column-move-right";
          "Mod+H" = "window-focus-left";
          "Mod+L" = "window-focus-right";

          "Mod+Up" = "window-focus-up";
          "Mod+Down" = "window-focus-down";
          "Mod+Left" = "window-focus-left";
          "Mod+Right" = "window-focus-right";

          "Mod+W" = bindOnce "column-toggle-tabbed";
          "Mod+Alt+H" = "column-focus-tab-previous";
          "Mod+Alt+L" = "column-focus-tab-next";
          "Mod+Alt+Shift+H" = "column-move-tab-previous";
          "Mod+Alt+Shift+L" = "column-move-tab-next";

          "Mod+BracketLeft" = bindOnce "window-consume-or-expel-left";
          "Mod+BracketRight" = bindOnce "window-consume-or-expel-right";
          "Mod+Comma" = bindOnce "window-consume-from-right";
          "Mod+Period" = bindOnce "window-consume-or-expel-right";
          "Mod+R" = "window-cycle-primary-extent";
          "Mod+Shift+R" = "window-cycle-secondary-extent";
          "Mod+F" = bindOnce "window-toggle-maximize";
          "Mod+Shift+F" = bindOnce "window-toggle-fullscreen";

          "Mod+Shift+Slash" = bindOnce "cheatsheet-toggle";
          "Mod+Return" = spawn "footclient";
          "Mod+Q" = bindOnce "window-close";
          "Mod+Shift+P" = spawn "${lib.getExe pkgs.hyprpicker} -a";
          "Mod+N" = spawn "footclient yazi";
          "Mod+D" = spawn "noctalia msg panel-toggle launcher";
          "Mod+P" = bindOnce "window-toggle-floating";
          "Mod+Ctrl+P" = bindOnce "window-toggle-pinned";
          "Mod+Space" = bindOnce "scratchpad-toggle tools";
          "Mod+Shift+Space" = bindOnce "window-toggle-scratchpad tools";
          "Mod+E" = spawn "umbriel-emacs";
          "Mod+Z" = spawn "cliphist list | fuzzel -d | cliphist decode | wl-copy";
          "Mod+F1" = spawn "noctalia msg session lock";
          "Mod+Shift+N" = spawn "noctalia msg panel-toggle control-center notifications";
          "Mod+O" = spawn "firefox";
          "Mod+Shift+O" = spawn "firefox -P Clean --new-window about:blank";
          "Mod+Alt+O" = spawn "firefox https://search.nixos.org/options";
          "Mod+Alt+P" = spawn "firefox https://search.nixos.org/packages";
          "Mod+Alt+G" = spawn "firefox https://gemini.google.com";
          "Mod+Shift+W" = spawn "looking-glass-client -f /dev/kvmfr0 -m KEY_INSERT -F -T";
          "Mod+Shift+V" = spawn "blueman-manager";
          "Mod+V" = spawn "pavucontrol";
          "Mod+Shift+M" = spawn "display-mirror";

          XF86AudioRaiseVolume = "spawn wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
          XF86AudioLowerVolume = "spawn wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-";
          XF86AudioMute = spawn "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          XF86AudioMicMute = spawn "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          XF86MonBrightnessUp = "spawn brightnessctl s 10%+";
          XF86MonBrightnessDown = "spawn brightnessctl s 10%-";
          XF86AudioNext = spawn "playerctl next";
          XF86AudioPause = spawn "playerctl play-pause";
          XF86AudioPlay = spawn "playerctl play-pause";
          XF86AudioPrev = spawn "playerctl previous";
        }
        // workspaceBinds
        // lib.optionalAttrs (host == "cerberus") { "Mod+A" = spawn "waydroid show-full-ui"; };
      };

      home.packages = [
        (pkgs.writers.writeNuBin "umbriel-emacs" { } (builtins.readFile ../shell/scripts/umbriel-emacs.nu))
      ];
    };
}
