{ ... }:
{
  flake.nixosModules.centaur =
    { lib, pkgs, ... }:
    let
      fontName = "JetBrainsMono Nerd Font";
      fontPackage = pkgs.nerd-fonts.jetbrains-mono;
    in
    {
      # Override the Iosevka defaults from common-fonts/common-theme-stylix.
      stylix.fonts = {
        monospace.name = lib.mkForce fontName;
        monospace.package = lib.mkForce fontPackage;
        sansSerif.name = lib.mkForce fontName;
        sansSerif.package = lib.mkForce fontPackage;
        serif.name = lib.mkForce fontName;
        serif.package = lib.mkForce fontPackage;
      };

      fonts.fontconfig.defaultFonts = {
        monospace = lib.mkForce [ fontName ];
        sansSerif = lib.mkForce [ fontName ];
        serif = lib.mkForce [ fontName ];
      };

      # Medium opacity for terminal windows (foot via the Stylix target).
      stylix.opacity.terminal = 0.8;
    };
}
