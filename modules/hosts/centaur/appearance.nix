{ ... }:
{
  flake.nixosModules.centaur.home-manager.users.lsimek =
    { pkgs, ... }:
    {
      stylix = {
        base16Scheme = import ../../features/common/theme/palettes/_autic.nix;

        opacity.terminal = 0.8;
      };
    };
}
