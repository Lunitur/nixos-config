let
  cacheDir = "/var/cache/ccache";
in
{
  flake.nixosModules.nix-ccache = {
    nix.settings.extra-sandbox-paths = [ cacheDir ];
    systemd.tmpfiles.rules = [ "d ${cacheDir} 2770 root nixbld -" ];
  };
}
