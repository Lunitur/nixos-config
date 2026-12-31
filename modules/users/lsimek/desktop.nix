{ inputs, ... }:
{
  flake.homeModules.desktop-lsimek =
    { ... }:
    {
      imports = [
        inputs.self.homeModules.desktop-umbriel
        inputs.self.homeModules.foot
        inputs.self.homeModules.fuzzel
        inputs.self.homeModules.noctalia
        inputs.self.homeModules.services-udiskie
        inputs.self.homeModules.shell-scripts
        inputs.self.homeModules.firefox
        inputs.self.homeModules.claude
        inputs.self.homeModules.git
        inputs.self.homeModules.helix
        inputs.self.homeModules.heroic
        inputs.self.homeModules.latex
        inputs.self.homeModules.ls-colors
        inputs.self.homeModules.mpv
        inputs.self.homeModules.nushell
        inputs.self.homeModules.yazi
        inputs.self.homeModules.starship
        inputs.self.homeModules.doom-emacs
        inputs.self.homeModules.packages-lsimek
        inputs.self.homeModules.zathura
      ];

      services.nextcloud-client = {
        enable = true;
        startInBackground = true;
      };
    };
}
