{ ... }:
{
  flake.nixosModules.centaur.home-manager.users.lsimek =
    { pkgs, ... }:
    let
      font = {
        name = "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
    in
    {
      stylix = {
        fonts = {
          monospace = font;
          sansSerif = font;
          serif = font;
        };

        opacity.terminal = 0.8;
      };
    };
}
