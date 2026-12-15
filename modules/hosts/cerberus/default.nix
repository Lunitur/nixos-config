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
        inputs.self.nixosModules.jupyter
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

      home-manager.users.carjin = {
        home.packages = [ pkgs.sshfs ];

        # The private key stays in ~/.ssh/victus-downloads, outside the Nix store.
        systemd.user.services.victus-downloads = {
          Unit = {
            Description = "Victus Downloads via SSHFS";
            StartLimitIntervalSec = 0;
          };
          Service = {
            Type = "exec";
            Environment = "PATH=/run/wrappers/bin:${pkgs.openssh}/bin";
            ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/mnt/victus-downloads";
            ExecStart = lib.concatStringsSep " " [
              "${pkgs.sshfs}/bin/sshfs -f -F /dev/null"
              "carjin@victus.netbird.selfhosted:/home/carjin/Downloads %h/mnt/victus-downloads"
              "-o IdentityFile=%h/.ssh/victus-downloads,IdentitiesOnly=yes,IdentityAgent=none,BatchMode=yes"
              "-o StrictHostKeyChecking=yes,UserKnownHostsFile=%h/.ssh/known_hosts"
              "-o delay_connect,reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,ConnectTimeout=10,idmap=user"
            ];
            ExecStop = "/run/wrappers/bin/fusermount3 -u %h/mnt/victus-downloads";
            ExecStopPost = "-/run/wrappers/bin/fusermount3 -uz %h/mnt/victus-downloads";
            Restart = "always";
            RestartSec = 15;
            TimeoutStopSec = 15;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };

      # The current kernel lacks legacy iptables support.
      virtualisation.waydroid.package = pkgs.waydroid-nftables;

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
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        settings.Autologin = {
          Session = "umbriel.desktop";
          User = "carjin";
        };
      };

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
