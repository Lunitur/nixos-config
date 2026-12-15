{
  inputs,
  ...
}:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixosUnstable "aarch64-linux" "nano";

  flake.nixosModules.nano =
    { ... }:
    {
      imports = [
        inputs.self.nixosModules.all
        inputs.simple-nixos-mailserver.nixosModules.default
        inputs.home-manager.nixosModules.default
        inputs.stylix.nixosModules.stylix
        inputs.self.nixosModules.server
        inputs.self.nixosModules.netbird-server
        {
          home-manager = {
            extraSpecialArgs = {
              inherit inputs;
              inherit (inputs) self;
            };
            users = {
              carjin = {
                imports = [
                  inputs.self.homeModules.user-carjin
                  inputs.self.homeModules.server
                ];
                home.stateVersion = "23.11";
              };
            };

            backupFileExtension = "backup";
            useGlobalPkgs = true;
          };
        }
      ];
    };
}
