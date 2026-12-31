{ inputs, ... }:
{
  flake.homeModules.user-lsimek =
    { ... }:
    {
      imports = [
        inputs.self.homeModules.all
        inputs.self.homeModules.theme-lsimek
      ];

      home.username = "lsimek";
      home.homeDirectory = "/home/lsimek";
      home.stateVersion = "26.05";
      programs.home-manager.enable = true;
    };
}
