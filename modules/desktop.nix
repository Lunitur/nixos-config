{
  inputs,
  pkgs,
  ...
}:
{
  flake.nixosModules.desktop =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.self.nixosModules.anarhizam-org
        inputs.self.nixosModules.antivirus
        inputs.self.nixosModules.avahi
        inputs.self.nixosModules.common-fonts
        inputs.self.nixosModules.common-scripts
        inputs.self.nixosModules.common-theme-support
        inputs.self.nixosModules.desktop-umbriel
        # inputs.self.nixosModules.features-desktop-uwsm
        # inputs.self.nixosModules.features-desktop-wlr
        inputs.self.nixosModules.hardware-audio
        inputs.self.nixosModules.hardware-ram
        inputs.self.nixosModules.hardware-usb-tethering
        inputs.self.nixosModules.performance
        # inputs.self.nixosModules.jupyter-carjin
        # inputs.self.nixosModules.kmonad
        inputs.self.nixosModules.moonlight
        inputs.self.nixosModules.network-base
        inputs.self.nixosModules.nix-ccache
        inputs.self.nixosModules.nix-ld
        inputs.self.nixosModules.polkit
        inputs.self.nixosModules.spotify
        inputs.self.nixosModules.syncthing
        inputs.self.nixosModules.sane
        inputs.self.nixosModules.services-udiskie
        inputs.self.nixosModules.claude
      ];
      nixpkgs.overlays = [
        inputs.self.overlays.brother
      ];

      environment.systemPackages = with pkgs; [
        gvfs
      ];

      boot.kernelParams = [
        "mitigations=off"
        "transparent_hugepage=always"
      ];
    };
}
