{ inputs, ... }:
{
  flake.homeModules.user-carjin =
    { ... }:
    {
      imports = [
        inputs.self.homeModules.all
        inputs.self.homeModules.theme-carjin
      ];

      home.username = "carjin";
      home.homeDirectory = "/home/carjin";
      programs.home-manager.enable = true;
    };
}
