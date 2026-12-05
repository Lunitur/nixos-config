{ ... }:
{
  flake.nixosModules.avahi =
    { config, lib, ... }:
    {
      # network discovery, mDNS
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        settings.publish = {
          disable-publishing = false;
          disable-user-service-publishing = false;
          publish-addresses = true;
          publish-domain = true;
        };
      };
    };
}
