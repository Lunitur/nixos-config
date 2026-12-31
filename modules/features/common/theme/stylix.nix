{ inputs, ... }:
{
  flake.homeModules.common-theme-stylix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors;
      iosevka = {
        name = lib.mkDefault "Iosevka";
        package = lib.mkDefault pkgs.iosevka-bin;
      };
    in
    {
      imports = [ inputs.stylix.homeModules.stylix ];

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

      config.stylix = {
        # Home Manager uses the host package set.
        overlays.enable = false;

        cursor = {
          name = lib.mkDefault "DMZ-Black";
          size = lib.mkDefault 10;
          package = lib.mkDefault pkgs.vanilla-dmz;
        };

        fonts = {
          monospace = iosevka;
          sansSerif = iosevka;
          serif = iosevka;

          sizes = {
            terminal = lib.mkDefault 13;
            applications = lib.mkDefault 11;
          };
        };

        icons = {
          enable = lib.mkDefault true;
          package = lib.mkDefault pkgs.papirus-icon-theme;
          dark = lib.mkDefault "Papirus-Dark";
          light = lib.mkDefault "Papirus-Light";
        };

        targets = {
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
    };

  flake.nixosModules.common-theme-support =
    { pkgs, ... }:
    {
      programs.dconf.enable = true;
      gtk.iconCache.enable = true;
      programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
    };
}
