{ inputs, ... }:
{
  flake.homeModules.desktop-carjin =
    { pkgs, ... }:
    {
      imports = [
        inputs.self.homeModules.common-dotfiles
        inputs.self.homeModules.common-fonts
        inputs.self.homeModules.common-theme-stylix
        inputs.self.homeModules.desktop-umbriel
        inputs.self.homeModules.packages-carjin
        inputs.self.homeModules.desktop-waybar
        inputs.self.homeModules.mcp-servers
        # inputs.self.homeModules.distrobox
        inputs.self.homeModules.doom-emacs
        inputs.self.homeModules.firefox
        inputs.self.homeModules.foot
        inputs.self.homeModules.fuzzel
        inputs.self.homeModules.claude
        inputs.self.homeModules.codex
        inputs.self.homeModules.git
        inputs.self.homeModules.helix
        inputs.self.homeModules.heroic
        inputs.self.homeModules.jujutsu
        inputs.self.homeModules.kitty
        inputs.self.homeModules.latex
        inputs.self.homeModules.ls-colors
        inputs.self.homeModules.mail
        inputs.self.homeModules.mpv

        inputs.self.homeModules.nushell
        inputs.self.homeModules.noctalia
        inputs.self.homeModules.octave
        # inputs.self.homeModules.pueue
        inputs.self.homeModules.services-udiskie
        inputs.self.homeModules.shell-scripts
        inputs.self.homeModules.ssh
        inputs.self.homeModules.starship
        # inputs.self.homeModules.swaync
        inputs.self.homeModules.typst
        inputs.self.homeModules.xdg-mime
        inputs.self.homeModules.yazi
        inputs.self.homeModules.zathura
        inputs.self.homeModules.zsh
      ];

      home.packages = with pkgs; [
        madbfs
        android-tools
        codex
      ];
    };
}
