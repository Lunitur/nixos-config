{ inputs, ... }:
{
  flake.nixosModules.cerberus =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.self.nixosModules.user-carjin
        inputs.self.nixosModules.user-lsimek
        inputs.self.nixosModules.jupyter-carjin
        inputs.self.nixosModules.sshfs-home
      ];

      boot.tmp = {
        useTmpfs = lib.mkForce true;
        tmpfsSize = lib.mkForce "16G";
      };

      # Nix 2.30+ builds outside /tmp. These limits allocate RAM only as used.
      fileSystems."/nix/var/nix/builds" = {
        device = "tmpfs";
        fsType = "tmpfs";
        options = [
          "size=48G"
          "mode=0755"
          "nosuid"
          "nodev"
        ];
      };
      systemd.services.nix-daemon.unitConfig.RequiresMountsFor = [ "/nix/var/nix/builds" ];

      boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
      boot.binfmt.preferStaticEmulators = true;

      boot.kernel.sysctl = {
        # Bound writeback bursts independently of RAM size; byte/ratio knobs are exclusive.
        "vm.dirty_background_ratio" = lib.mkForce null;
        "vm.dirty_ratio" = lib.mkForce null;
        "vm.dirty_background_bytes" = 536870912;
        "vm.dirty_bytes" = 4294967296;
      };

      environment.systemPackages = with pkgs; [
        btrfs-progs
        pcsx2
        moonlight-qt
        wireshark
        tshark
        nikto
        firefox
        kdePackages.ghostwriter
        jetbrains.pycharm
        mfcl3730cdnlpr
        rnote
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.qwen-asr-gpu
      ];

      users.users.carjin.openssh.authorizedKeys.keys = [
        ''restrict,from="100.116.188.233,fd27:e52a:4696:f40:2d36:af49:32ac:e3b0",command="internal-sftp -d /home/carjin" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOCGYT0dI4nD7CgANdciJDAO3okPOXciuPFhToT5p4uC victus-cerberus''
      ];

      services.sshfs-home = {
        enable = true;
        user = "carjin";
        hosts.victus = {
          host = "victus.netbird.selfhosted";
          # The private key stays in ~/.ssh/victus-downloads, outside the Nix store.
          identityFile = "%h/.ssh/victus-downloads";
        };
        hosts.vayu = {
          host = "vayu.netbird.selfhosted";
          identityFile = "%h/.ssh/vayu";
        };

      };

      # The current kernel lacks legacy iptables support.
      virtualisation.waydroid.package = pkgs.waydroid-nftables;

      programs.rog-control-center.enable = true;

      systemd.services.waydroid-container = {
        path = [
          (pkgs.callPackage ../../_packages/waydroid-sensors { })
          pkgs.procps
        ];
        environment = {
          WAYDROID_IIO_ACCEL_NAME = "accel_3d";
          # The PX13's AMD SFH reports raw values in m/s² despite its HID scale.
          WAYDROID_IIO_ACCEL_SCALE = "1";
          # Rotate the sensor's screen-plane axes by 180 degrees for Android.
          WAYDROID_IIO_ACCEL_INVERT_XY = "1";
        };
      };

      services.printing = {
        enable = true;
        drivers = with pkgs; [
          mfcl3730cdnlpr
          mfcl3730cdncupswrapper
        ];
      };

      services.xserver.enable = true;
      services.displayManager.noctalia-greeter.enable = true;

      programs.wireshark.enable = true;

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };

      services.upower = {
        enable = true;
        percentageAction = 5;
      };
      services.tlp.settings = {
        TLP_AUTO_SWITCH = 1;
        TLP_PROFILE_AC = "PRF";
        TLP_PROFILE_BAT = "BAL";
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
        USB_DENYLIST = "046d:c246"; # Logitech G300
      };
      services.libinput.enable = true;

      powerManagement = {
        enable = true;
        powertop.enable = false; # Let TLP own power tuning.
      };

      services.logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "ignore";
      };

      systemd.sleep.settings.Sleep = {
        AllowSuspend = true;
        AllowHibernation = false;
        AllowHybridSleep = false;
        AllowSuspendThenHibernate = false;
      };

      hardware.bluetooth.enable = true;
      services.blueman.enable = true;

      # Keep SFH power management, but do not activate firmware posture sensing.
      boot.extraModulePackages = [
        (config.boot.kernelPackages.callPackage ./_tablet-mode/amd-sfh.nix { })
      ];
      boot.kernelParams = [ "module_blacklist=amd_sfh_tabletmode" ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking.hostName = "cerberus";

      system.stateVersion = "26.05";
    };
}
