{ inputs, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixosUnstable "x86_64-linux" "cerberus";

  flake.nixosModules.cerberus = {
    imports = [
      inputs.self.nixosModules.all
      inputs.self.nixosModules.desktop
      inputs.self.nixosModules.waydroid
      inputs.nixos-hardware.nixosModules.common-cpu-amd
      inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate
      inputs.nixos-hardware.nixosModules.common-gpu-amd
      inputs.nixos-hardware.nixosModules.common-pc-laptop
      inputs.nixos-hardware.nixosModules.common-pc-laptop-ssd
      inputs.nixos-hardware.nixosModules.common-hidpi
      inputs.home-manager.nixosModules.default
      inputs.stylix.nixosModules.stylix
      inputs.nix-flatpak.nixosModules.nix-flatpak
      {
        home-manager = {
          extraSpecialArgs = {
            inherit inputs;
            inherit (inputs) self;
          };
          users.carjin = {
            imports = [
              inputs.self.homeModules.user-carjin
              inputs.self.homeModules.desktop-carjin
            ];
            home.stateVersion = "26.05";
          };

          users.lsimek = {
            imports = [
              inputs.self.homeModules.user-lsimek
              inputs.self.homeModules.desktop-lsimek
            ];
          };

          backupFileExtension = "backup";
          useGlobalPkgs = true;
        };
      }
    ];

    services.flatpak = {
      enable = true;
      packages = [ "io.github.chidiwilliams.Buzz" ];
      update = {
        onActivation = false;
        auto = {
          enable = true;
          onCalendar = "weekly";
        };
      };
    };
  };
}
