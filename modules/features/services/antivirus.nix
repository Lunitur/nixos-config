{
  flake.nixosModules.antivirus =
    { config, ... }:
    let
      downloads = "${config.users.users.carjin.home}/Downloads";
    in
    {
      services.clamav = {
        daemon.enable = true;
        updater.enable = true;
        scanner = {
          enable = true;
          scanDirectories = [ downloads ];
        };
      };

      systemd.services.clamdscan = {
        unitConfig.ConditionPathIsDirectory = downloads;
        serviceConfig.User = "carjin";
      };
      systemd.timers.clamdscan.timerConfig.Persistent = true;
    };
}
