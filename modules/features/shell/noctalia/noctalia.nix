{ ... }:
{
  flake.homeModules.noctalia =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      # `programs.noctalia` is an upstream home-manager option (and `pkgs.noctalia`
      # an upstream nixpkgs package), so no noctalia flake input is needed.

      # Keep the exported Noctalia theme; Stylix otherwise replaces it.
      stylix.targets.noctalia.enable = false;

      programs.noctalia = {
        enable = true;
        package = pkgs.noctalia;
        systemd.enable = true;
        settings = lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./config.toml)) (
          {
            wallpaper.default.path = toString config.stylix.image;
          }
          // lib.optionalAttrs (osConfig.networking.hostName == "corebook") {
            idle.behavior = {
              dim = {
                timeout = 120;
                command = "brightnessctl -s set 10%";
              };
              keyboard-backlight.enabled = false;
              lock.timeout = 300;
              screen-off.timeout = 330;
            };
          }
        );
      };
    };
}
