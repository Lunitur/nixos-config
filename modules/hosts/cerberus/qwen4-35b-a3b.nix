{ inputs, ... }:
{
  flake.nixosModules.cerberus =
    { lib, pkgs, ... }:
    let
      gufo = inputs.gufo.packages.${pkgs.stdenv.hostPlatform.system}.release;
      hf = "${pkgs.python3Packages.huggingface-hub}/bin/hf";
      model = "qwen4-35b-a3b";
      weights = "UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      projector = "mmproj-BF16.gguf";
      context = "262144";
      host = "127.0.0.1";
      port = "8081";
      baseUrl = "http://${host}:${port}";
      instructions = pkgs.writeText "qwen-coding-instructions.md" ''
        You are a coding assistant. Follow the user's request and project instructions.
        Inspect relevant files before editing, keep changes focused, and preserve unrelated work.
        Respect tool permissions and ask before destructive actions.
        Run relevant checks and report the results concisely.
      '';
    in
    {
      environment.systemPackages = [
        (pkgs.writeShellScriptBin "codex-qwen" ''
          exec ${lib.getExe pkgs.codex} --no-daemon --model ${model} \
            -c 'model_provider="gufo"' \
            -c 'model_providers.gufo={name="Gufo",base_url="${baseUrl}/v1",wire_api="responses"}' \
            -c 'model_context_window=${context}' \
            -c 'model_reasoning_effort="none"' \
            -c 'model_instructions_file="${instructions}"' \
            -c 'features.multi_agent=false' \
            -c 'features.multi_agent_v2=false' \
            -c 'features.goals=false' \
            -c 'web_search="disabled"' "$@"
        '')
        (pkgs.writeShellScriptBin "claude-qwen" ''
          unset ANTHROPIC_API_KEY CLAUDE_CODE_OAUTH_TOKEN
          export ANTHROPIC_AUTH_TOKEN=local
          export ANTHROPIC_BASE_URL="${baseUrl}"
          export ANTHROPIC_MODEL="${model}"
          export ANTHROPIC_DEFAULT_OPUS_MODEL="${model}"
          export ANTHROPIC_DEFAULT_SONNET_MODEL="${model}"
          export ANTHROPIC_DEFAULT_HAIKU_MODEL="${model}"
          export CLAUDE_CODE_SUBAGENT_MODEL="${model}"
          export CLAUDE_CODE_MAX_CONTEXT_TOKENS="${context}"
          export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

          tools=(--tools=Bash,Edit,Glob,Grep,Read,Write)
          prompt=(--system-prompt-file ${instructions})
          for arg in "$@"; do
            case "$arg" in
              --tools|--tools=*) tools=() ;;
              --system-prompt|--system-prompt=*|--system-prompt-file|--system-prompt-file=*) prompt=() ;;
              --) break ;;
            esac
          done
          exec ${lib.getExe pkgs.claude-code} --dangerously-skip-permissions \
            "''${tools[@]}" "''${prompt[@]}" "$@"
        '')
      ];

      systemd.services.gufo-qwen4 = {
        description = "Qwen4 35B-A3B with MTP";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        # Both models together exceed the shared GPU memory limit.
        conflicts = [ "gufo.service" ];
        after = [
          "gufo.service"
          "network-online.target"
        ];

        script = ''
          export HOME="$STATE_DIRECTORY" XDG_CACHE_HOME="$CACHE_DIRECTORY"
          model_dir="$STATE_DIRECTORY/models"
          ${hf} download unsloth/Qwen4-35B-A3B-GGUF \
            --revision 85a51187d937d87d799be9a10fa30732ee31432c \
            --include 'UD-Q4_K_XL/*.gguf' --include ${projector} --local-dir "$model_dir"
          exec ${gufo}/bin/gufo serve llm \
            --model "$model_dir/${weights}" --mmproj "$model_dir/${projector}" \
            --speculative mtp \
            --served-model-name ${model} --context ${context} --sessions 1 \
            --cache-ram-bytes 1073741824 --host ${host} --port ${port}
        '';

        serviceConfig = {
          Type = "exec";
          DynamicUser = true;
          SupplementaryGroups = [
            "video"
            "render"
          ];
          StateDirectory = "gufo-qwen4";
          CacheDirectory = "gufo-qwen4";
          LimitMEMLOCK = "infinity";
          Restart = "on-failure";
          RestartSec = 15;
          PrivateTmp = true;
          ProtectHome = true;
          ProtectSystem = "strict";
          NoNewPrivileges = true;
        };
      };
    };
}
