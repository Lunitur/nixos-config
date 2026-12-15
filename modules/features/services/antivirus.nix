{
  flake.nixosModules.antivirus =
    { ... }:
    {
      services.clamav = {
        daemon.enable = true;
        updater.enable = true;
      };
    };
}
