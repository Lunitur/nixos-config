{ inputs, ... }:
{
  flake.nixosModules.vayu =
    { config, pkgs, ... }:
    {
      hardware.vayu = {
        enable = true;
        camera.enable = true;
        sensors.enable = true;
        usbGadget.enable = true;
        kernel.ccache.enable = true;
        # Cross-build only the kernel; userspace keeps native aarch64 cache packages.
        kernel.package = inputs.vayu.packages.x86_64-linux.kernel;
      };

      boot.initrd.supportedFilesystems = [ "btrfs" ];
      boot.initrd.systemd.storePaths = [ pkgs.btrfs-progs ];

      # Slow UFS enumeration can leave the second btrfs member unregistered
      # when the initrd starts waiting for the root device by label.
      boot.initrd.systemd.services.btrfs-scan-devices = {
        description = "Scan all block devices for btrfs members (multi-device root)";
        wantedBy = [ "initrd-root-device.target" ];
        before = [ "initrd-root-device.target" ];
        after = [ "systemd-udev-trigger.service" ];
        unitConfig.DefaultDependencies = "no";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          # Use the initrd's systemd package because systemdMinimal lacks udevadm.
          ExecStart = [
            "${config.boot.initrd.systemd.package}/bin/udevadm settle"
            "${pkgs.btrfs-progs}/bin/btrfs device scan"
          ];
        };
      };

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-label/nixos-btrfs";
          fsType = "btrfs";
          options = [
            "compress=zstd"
            "noatime"
            # Allow both UFS partitions of the multi-device root to appear.
            "x-systemd.device-timeout=120s"
          ];
        };
        "/boot" = {
          device = "/dev/disk/by-label/esp";
          fsType = "vfat";
        };
      };

      # Created and validated with Btrfs tools; all extents are on /dev/sda32.
      swapDevices = [
        {
          device = "/swap/swapfile";
          priority = 10;
        }
      ];
    };
}
