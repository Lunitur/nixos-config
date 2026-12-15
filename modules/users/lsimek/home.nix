{ inputs, ... }:
{
  flake.homeModules.user-lsimek =
    { ... }:
    {
      imports = [
        inputs.self.homeModules.all
      ];

      home.username = "lsimek";
      home.homeDirectory = "/home/lsimek";
      home.stateVersion = "26.05";
      programs.home-manager.enable = true;
    };
}
