{ ... }:
{
  flake.homeModules.nushell =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      # Nushell resolves sourced files while parsing, before startup commands run.
      home.activation.nushellInit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -e "$HOME/.init.nu" ]; then
          run touch "$HOME/.init.nu"
        fi
      '';

      programs = {
        nix-index.enableNushellIntegration = true;
        nushell = {
          enable = true;
          loadSessionVariables = true;

          settings = {
            edit_mode = "vi";
            show_banner = false;
            completions = {
              case_sensitive = false;
              quick = true;
              partial = true;
              algorithm = "fuzzy";
              external.enable = true;
            };
            keybindings = lib.hm.nushell.mkNushellInline ''
              (config default).keybindings ++ ${
                lib.hm.nushell.toNushell { } [
                  {
                    name = "partial_accept_suggestion";
                    modifier = "control";
                    keycode = "char_l";
                    mode = [ "vi_insert" ];
                    event.send = "HistoryHintWordComplete";
                  }
                  {
                    name = "run_in_bash";
                    modifier = "control";
                    keycode = "char_b";
                    mode = [
                      "emacs"
                      "vi_insert"
                      "vi_normal"
                    ];
                    event = [
                      {
                        send = "executehostcommand";
                        cmd = ''let cmd = (commandline); if not ($cmd | is-empty) { print ""; bash -c $cmd; commandline edit --replace "" }'';
                      }
                    ];
                  }
                ]
              }
            '';
          };
          extraConfig = ''
            $env.PATH = (
              $env.PATH
              | split row (char esep)
              | append "/usr/bin"
              | append $"($env.HOME)/.config/emacs/bin"
              | uniq
            )

            $env.CARAPACE_BRIDGES = 'fish,zsh,bash'

            ${import ./_zoxide.nix}
            ${import ./_startup.nix}

            const init_path = $"($nu.home-dir)/.init.nu"
            source $init_path

            let emacs_env = $"($nu.home-dir)/Nextcloud/env/emacs.env"
            if ($emacs_env | path exists) {
                open $emacs_env | load-env
            }
          '';
          shellAliases = {
            cd = "z";
            vi = "hx";
            vim = "hx";
            nano = "hx";
            cat = "bat";
            tree = "eza --tree";
            grep = "rga";
            rg = "rga";
            pkgs = "hx ~/nixos/users/carjin/packages.nix";
            nixos-switch = "nh os switch ~/nixos";
            nixos = "hx ~/nixos";
            # lls = "ls -l | reject target num_links inode readonly created accessed";
            nix-repl = "nixos-rebuild repl --flake ~/nixos#${osConfig.networking.hostName}";
            nix-eval = "nix eval ~/nixos/#nixosConfigurations.${osConfig.networking.hostName}.config.system.build.toplevel.drvPath";
            nh-victus = "nh os switch ~/nixos -- --substituters \"http://cache.nixos.org http://victus\" ";
            em = "emacsclient -t";
            cpro = "claude-deepseek --allow-dangerously-skip-permissions --permission-mode bypassPermissions --model deepseek-v4-pro[1m]";
            cflash = "claude-deepseek --allow-dangerously-skip-permissions --permission-mode bypassPermissions --model deepseek-v4-flash[1m]";
            capro = "claude-anthropic --allow-dangerously-skip-permissions --permission-mode bypassPermissions";
            caflash = "claude-anthropic --allow-dangerously-skip-permissions --permission-mode bypassPermissions --model sonnet";
            dsh = "nix run github:numtide/llm-agents.nix#dsh --";
            codex = "nix run github:numtide/llm-agents.nix#codex -- --yolo --profile lean";
            agy = "nix run github:numtide/llm-agents.nix#antigravity-cli --";
          };
        };
        carapace.enable = true;
        carapace.enableNushellIntegration = true;
      };
      home.packages = with pkgs; [ zoxide ];
    };
}
