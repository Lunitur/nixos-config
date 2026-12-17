{ ... }:
{
  flake.nixosModules.sshfs-home =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.sshfs-home;

      hostType = lib.types.submodule (
        { name, config, ... }:
        {
          options = {
            host = lib.mkOption {
              type = lib.types.str;
              default = name;
              description = "SSH hostname or alias of the remote machine.";
            };
            user = lib.mkOption {
              type = lib.types.str;
              default = cfg.user;
              description = "User on the remote machine whose home directory is mounted.";
            };
            path = lib.mkOption {
              type = lib.types.str;
              default = "/home/${config.user}";
              description = "Remote directory to mount.";
            };
            mountPoint = lib.mkOption {
              type = lib.types.str;
              default = "%h/${name}";
              description = "Local mount point; defaults to ~/<hostname>.";
            };
            identityFile = lib.mkOption {
              type = lib.types.str;
              default = "%h/.ssh/${name}";
              description = "Private key used to authenticate to the remote host.";
            };
            extraOptions = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Additional sshfs -o options.";
            };
          };
        }
      );
    in
    {
      options.services.sshfs-home = {
        enable = lib.mkEnableOption "SSHFS mounts of remote hosts' home directories";
        user = lib.mkOption {
          type = lib.types.str;
          default = "carjin";
          description = "Local user for whom to run the SSHFS user services.";
        };
        hosts = lib.mkOption {
          type = lib.types.attrsOf hostType;
          default = { };
          description = ''
            Remote hosts to mount. The attribute name is the hostname and the
            default mount point is ~/<hostname>.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        programs.fuse.enable = true;

        home-manager.users.${cfg.user} = {
          home.packages = [ pkgs.sshfs ];

          systemd.user.services = lib.mapAttrs' (
            name: hostCfg:
            lib.nameValuePair "sshfs-${name}" {
              Unit = {
                Description = "Mount ${name} home via SSHFS";
                StartLimitIntervalSec = 0;
              };
              Service = {
                Type = "exec";
                Environment = "PATH=/run/wrappers/bin:${pkgs.openssh}/bin";
                ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${hostCfg.mountPoint}";
                ExecStart = lib.concatStringsSep " " (
                  [
                    "${pkgs.sshfs}/bin/sshfs -f -F /dev/null"
                    "${hostCfg.user}@${hostCfg.host}:${hostCfg.path} ${hostCfg.mountPoint}"
                    "-o IdentityFile=${hostCfg.identityFile},IdentitiesOnly=yes,IdentityAgent=none,BatchMode=yes"
                    "-o StrictHostKeyChecking=yes,UserKnownHostsFile=%h/.ssh/known_hosts"
                    # No delay_connect: a failed SSH connection must not leave a dead
                    # FUSE mount in $HOME, which hangs every listing of the home dir.
                    "-o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,ConnectTimeout=10,idmap=user"
                  ]
                  ++ map (opt: "-o ${opt}") hostCfg.extraOptions
                );
                ExecStop = "/run/wrappers/bin/fusermount3 -u ${hostCfg.mountPoint}";
                ExecStopPost = "-/run/wrappers/bin/fusermount3 -uz ${hostCfg.mountPoint}";
                Restart = "always";
                RestartSec = 15;
                TimeoutStopSec = 15;
              };
              Install.WantedBy = [ "default.target" ];
            }
          ) cfg.hosts;
        };
      };
    };
}
