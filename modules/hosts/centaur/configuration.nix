{
  inputs,
  ...
}:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixosUnstable "x86_64-linux" "centaur";

  flake.nixosModules.centaur = {
    imports = [
      inputs.self.nixosModules.all
      inputs.self.nixosModules.desktop
      inputs.nixos-hardware.nixosModules.common-cpu-amd
      inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate
      inputs.nixos-hardware.nixosModules.common-pc-laptop
      inputs.nixos-hardware.nixosModules.common-pc-laptop-ssd
      inputs.nixos-hardware.nixosModules.common-hidpi
      inputs.home-manager.nixosModules.default
      inputs.stylix.nixosModules.stylix
      {
        home-manager = {
          extraSpecialArgs = {
            inherit inputs;
            inherit (inputs) self;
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
  };
}
