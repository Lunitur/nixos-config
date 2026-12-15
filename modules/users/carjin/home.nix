{ inputs, ... }:
{
  flake.homeModules.user-carjin =
    { ... }:
    {
      imports = [
        inputs.self.homeModules.all
      ];

      home.username = "carjin";
      home.homeDirectory = "/home/carjin";
      programs.home-manager.enable = true;
    };
}
