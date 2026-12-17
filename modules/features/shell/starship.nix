{ ... }:
{
  flake.homeModules.starship =
    { lib, ... }:
    {
      programs.starship = {
        enable = true;
        enableZshIntegration = true;
        enableNushellIntegration = true;
        enableBashIntegration = true;
        settings = {
          format = lib.concatStrings [
            "$os"
            "$username"
            "$hostname"
            "$directory"
            "$git_branch"
            "$git_state"
            "$git_status"
            "$c"
            "$elixir"
            "$elm"
            "$golang"
            "$haskell"
            "$java"
            "$julia"
            "$nodejs"
            "$nim"
            "$rust"
            "$scala"
            "$nix_shell"
            "$fill"
            "$cmd_duration"
            "$status"
            "$line_break"
            "$character"
          ];

          fill.symbol = " ";

          os = {
            disabled = false;
            symbols = {
              NixOS = " ";
            };
            style = "cyan";
          };

          username = {
            show_always = true;
            style_user = "yellow bold";
            style_root = "red bold";
            format = "[$user]($style)";
          };

          hostname = {
            ssh_only = true;
            ssh_symbol = "󰣀 ";
            style = "white dimmed";
            format = "@[$hostname]($style) ";
          };

          directory = {
            read_only = " 󰌾";
            home_symbol = " ~";
            style = "cyan bold";
            truncate_to_repo = true;
            truncation_length = 3;
            truncation_symbol = "./";
            format = " in [$path]($style)[$read_only]($read_only_style) ";
          };

          git_branch = {
            symbol = "󰊢 ";
            style = "purple bold";
            format = "on [$symbol$branch]($style) ";
          };

          git_status = {
            format = "([$all_status$ahead_behind]($style)) ";
            style = "cyan bold";
            conflicted = "=$count ";
            ahead = "⇡$count ";
            behind = "⇣$count ";
            diverged = "⇕⇡$ahead_count⇣$behind_count ";
            untracked = "?$count ";
            stashed = "≡$count ";
            modified = "!$count ";
            staged = "+$count ";
            renamed = "»$count ";
            deleted = "✘$count ";
          };

          git_state = {
            format = "\([$state( $progress_current/$progress_total)]($style)\) ";
            style = "bright-black";
          };

          nix_shell = {
            symbol = "❄️ ";
            style = "cyan bold";
            format = "via [$symbol$state( \($name\))]($style) ";
          };

          cmd_duration = {
            min_time = 500;
            style = "yellow bold";
            format = "took [$duration]($style) ";
          };

          status = {
            disabled = false;
            symbol = "✘";
            format = "[$symbol $status]($style) ";
          };

          character = {
            success_symbol = "[❯](green bold)";
            error_symbol = "[❯](red bold)";
            vicmd_symbol = "[❮](blue bold)";
          };

          # Language specific improvements using the palette
          rust = {
            symbol = " ";
            style = "red bold"; # Rust is usually reddish
          };
          golang = {
            symbol = " ";
            style = "cyan bold";
          };
          elixir = {
            symbol = " ";
            style = "purple bold";
          };
          haskell = {
            symbol = " ";
            style = "purple bold";
          };
          nodejs = {
            symbol = "󰎙 ";
            style = "orange bold";
          };
          docker_context.symbol = " ";
          kubernetes.disabled = false;
        };
      };
    };
}
