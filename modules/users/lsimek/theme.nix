{ inputs, ... }:
{
  flake.homeModules.theme-lsimek = {
    imports = [
      inputs.self.homeModules.common-fonts
      inputs.self.homeModules.common-theme-stylix
    ];

    stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = import ../../features/common/theme/palettes/_green.nix;
      image = ../../features/common/theme/wallpapers/desktop7.png;
    };
  };
}
