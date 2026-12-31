{ inputs, ... }:
{
  flake.homeModules.theme-lsimek =
    { pkgs, ... }:
    let
      libertinus = {
        name = "Libertinus";
        package = pkgs.libertinus;
      };
      jetbrains-mono = {
        name = "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
    in
    {
      imports = [
        inputs.self.homeModules.common-fonts
        inputs.self.homeModules.common-theme-stylix
      ];

      stylix = {
        enable = true;

        fonts = {
          monospace = jetbrains-mono;
          sansSerif = libertinus;
          serif = libertinus;
        };

        polarity = "dark";
        base16Scheme = import ../../features/common/theme/palettes/_green.nix;
        image = ../../features/common/theme/wallpapers/desktop7.png;
      };
    };
}
