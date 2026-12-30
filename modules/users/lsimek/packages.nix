{ ... }:
{
  flake.homeModules.packages-lsimek =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        thunderbird
        signal-desktop
      ];
    };
}
