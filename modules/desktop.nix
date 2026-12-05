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
        inputs.self.nixosModules.common-theme-stylix
        inputs.self.nixosModules.desktop-umbriel
        # inputs.self.nixosModules.features-desktop-uwsm
        # inputs.self.nixosModules.features-desktop-wlr
        inputs.self.nixosModules.hardware-audio
        inputs.self.nixosModules.hardware-ram
        inputs.self.nixosModules.hardware-usb-tethering
        inputs.self.nixosModules.performance
        # inputs.self.nixosModules.jupyter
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
        madbfs
        android-tools
        # config.multiverse.instance.fast.tip.codex
        codex
      ];

      boot.kernelParams = [
        "mitigations=off"
        "transparent_hugepage=always"
      ];
    };

  flake.homeModules.desktop = {
    imports = [
      inputs.self.homeModules.common-dotfiles
      inputs.self.homeModules.common-fonts
      inputs.self.homeModules.common-theme-stylix
      inputs.self.homeModules.desktop-umbriel
      inputs.self.homeModules.desktop-packages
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
  };

  flake.nixosModules.victus =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # performous
        # ultrastardx
      ];
    };
}
