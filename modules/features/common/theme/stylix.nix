{ ... }:
{
  flake.homeModules.common-theme-stylix =
    { config, lib, ... }:
    let
      colors = config.lib.stylix.colors;
    in
    {
      options.theme.colors = lib.mkOption {
        description = "Semantic aliases for the active Stylix palette (hex without #).";
        type = lib.types.attrsOf lib.types.str;
        default = {
          background = colors.base00;
          mantle = colors.base01;
          grey-dark = colors.base02;
          grey = colors.base03;
          grey-light = colors.base04;
          text = colors.base05;
          primary-pale = colors.base06;
          highlight = colors.base07;
          error = colors.red;
          orange = colors.orange;
          yellow = colors.yellow;
          primary = colors.green;
          secondary = colors.blue;
          info = colors.cyan;
          magenta = colors.magenta;
          brown = colors.brown;
        };
      };

      config.stylix.targets = {
        firefox.profileNames = [
          "default"
          "clean"
        ];
        # rofi is not used; disabling it avoids warnings from its renamed options.
        rofi.enable = false;
        # Noctalia exports its own theme; Stylix otherwise replaces it.
        noctalia.enable = false;
      };
    };

  flake.nixosModules.common-theme-stylix =
    {
      pkgs,
      ...
    }:
    {
      programs.dconf.enable = true;
      gtk.iconCache.enable = true;
      programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
      stylix = {
        enable = true;
        polarity = "dark";
        base16Scheme = import ./palettes/_green.nix;

        cursor = {
          name = "DMZ-Black";
          size = 10;
          package = pkgs.vanilla-dmz;
        };

        fonts = {
          emoji = {
            name = "Noto Color Emoji";
            package = pkgs.noto-fonts-color-emoji;
          };
          monospace = {
            name = "Iosevka";
            package = pkgs.iosevka-bin;
          };
          sansSerif = {
            name = "Iosevka";
            package = pkgs.iosevka-bin;
          };
          serif = {
            name = "Iosevka";
            package = pkgs.iosevka-bin;
          };

          sizes = {
            terminal = 13;
            applications = 11;
          };
        };

        image = ./wallpapers/desktop7.png;

        targets.nixos-icons.enable = true;

        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          dark = "Papirus-Dark";
          light = "Papirus-Light";
        };
      };
    };
}
