{
  inputs,
  ...
}:
{
  flake.nixosModules.centaur =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.self.nixosModules.user-lsimek
        inputs.self.nixosModules.kmonad
      ];

      services.gnome.gnome-keyring.enable = true;
      security.pam.services.lsimek.enableGnomeKeyring = true;

      services.xserver.enable = true;
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        settings = {
          Autologin = {
            Session = "umbriel.desktop";
            User = "lsimek";
          };
        };
      };

      programs.gamescope = {
        enable = true;
        capSysNice = true; # Essential for high-priority scheduling (smooth frame pacing)
      };

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };

      boot.supportedFilesystems = [ "ntfs" ];

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      # Load nvidia driver for Xorg and Wayland
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        forceFullCompositionPipeline = true;

        # Modesetting is required.
        modesetting.enable = true;

        # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
        powerManagement.enable = false;

        # Fine-grained power management. Turns off GPU when not in use.
        powerManagement.finegrained = false;

        # Use the NVidia open source kernel module (not to be confused with the
        # independent third-party "nouveau" open source driver).
        open = false;

        # Enable the Nvidia settings menu, accessible via `nvidia-settings`.
        nvidiaSettings = true;

        package = config.boot.kernelPackages.nvidiaPackages.beta;
      };

      services._3proxy = {
        enable = true;
        services = [
          {
            type = "socks";
            auth = [ "strong" ];
            acl = [
              {
                rule = "allow";
                users = [ "master" ];
              }
            ];
          }
        ];
        usersFile = "/etc/3proxy.passwd";
      };

      environment.etc."3proxy.passwd".text = ''
        master:CR:$1$czCls9cH$.zIWiB42e4huFnrGAbwos.
      '';

      networking.firewall.allowedUDPPorts = [ 1080 ];
      networking.firewall.allowedTCPPorts = [ 1080 ];

      services.libinput.enable = true;
      hardware.bluetooth.enable = true;

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking.hostName = "centaur";

      fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
      ];

      environment.systemPackages = with pkgs; [
        thunar
        picom
        pueue
        jetbrains.pycharm
        kdePackages.ghostwriter
      ];

      system.stateVersion = "23.11";
    };
}
