{
  stdenv,
  fetchFromGitHub,
  fetchurl,
  openblas,
  linkFarm,
  ffmpeg-headless,
  lib,
  rocmPackages,
  writeShellApplication,
  rocmSupport ? false,
}:
let
  name = if rocmSupport then "qwen-asr-gpu" else "qwen-asr";
  binary = if rocmSupport then "qwen_asr_rocm" else "qwen_asr";
  inherit (rocmPackages) clr rocblas;

  runtime = stdenv.mkDerivation {
    pname = "${name}-runtime";
    version = "unstable-2026-09-30";
    src = fetchFromGitHub {
      owner = "antirez";
      repo = "qwen-asr";
      rev = "924694251d9e0f18e5d86bbd06aa3ab5f870002d";
      hash = "sha256-LsSbCPEf50o7rzHDN0+SL30iZhl2x5pYLik9pLVKXso=";
    };

    buildInputs =
      if rocmSupport then
        [
          clr
          rocblas
        ]
      else
        [ openblas ];
    preBuild = ''
      makeFlagsArray+=("CC=${stdenv.cc.targetPrefix}cc")
    ''
    + (
      if rocmSupport then
        ''
          makeFlagsArray+=(
            "GPU_ARCH=gfx1151"
            "ROCM_PATH=${clr}"
            "HIPCC=${clr}/bin/hipcc"
              "HIPFLAGS=-O3 -std=c++17 -I${lib.getDev rocblas}/include"
            "ROCM_CFLAGS=-Wall -Wextra -O3"
            "ROCM_LDFLAGS=-L${rocblas}/lib -Wl,-rpath,${rocblas}/lib -lrocblas -lm -lpthread"
          )
        ''
      else
        ''
          makeFlagsArray+=(
            "CFLAGS=-O3 -ffast-math -DUSE_BLAS -DUSE_OPENBLAS"
            "LDFLAGS=-lopenblas -lm -lpthread"
          )
        ''
    );
    buildFlags = [ (if rocmSupport then "rocm" else binary) ];
    enableParallelBuilding = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 ${binary} "$out/bin/${binary}"
      runHook postInstall
    '';
  };

  model =
    size: revision: hashes:
    linkFarm "qwen3-asr-${size}" (
      lib.mapAttrsToList (name: hash: {
        inherit name;
        path = fetchurl {
          url = "https://huggingface.co/Qwen/Qwen3-ASR-${size}/resolve/${revision}/${name}";
          inherit hash;
        };
      }) (commonFiles // hashes)
    );
  commonFiles = {
    "generation_config.json" = "sha256-HaUngk2B4HEY+s/0N+A/LiSiMxHjvesjaJc/535fJ1w=";
    "merges.txt" = "sha256-iDHk8aBERxNA98CoPXvXEwaluGfpX9hw900MUwipBNU=";
    "vocab.json" = "sha256-yhDX6fs+0YV13R4neiV5wW0QjjLydDloSvoOELFECRA=";
  };
  small = model "0.6B" "5eb144179a02acc5e5ba31e748d22b0cf3e303b0" {
    "config.json" = "sha256-dtOuRgHOk5gwslF/SmytuGzFExbDkAr2sCCwUcIaR4w=";
    "model.safetensors" = "sha256-edbL1MmMe7/+nbLtrAf1bNZjfQ1ZRLJ/bCuDU4QDI+o=";
  };
  large = model "1.7B" "7278e1e70fe206f11671096ffdd38061171dd6e5" {
    "config.json" = "sha256-LnSnUVSLitfXUm0pNlrYFEw0XYtBKxFS0l3GaYRScS8=";
    "model-00001-of-00002.safetensors" = "sha256-pM0fGgTZC3V9x/fdJiVOaaATsZ6A7+WQqDxqO96GCNY=";
    "model-00002-of-00002.safetensors" = "sha256-bgudngni4COOfvPMikhKs4fpG5DxkAvt+IvJLXkpzPw=";
    "model.safetensors.index.json" = "sha256-+ZRzn+OOUhC54+jObGMHMV4s6sPLYw57dBTWnc5SD2A=";
  };
  command = "${runtime}/bin/${binary}";
in
writeShellApplication {
  inherit name;
  text = ''
    case "''${1:---help}" in
      -h|--help)
        echo 'Usage: ${name} ${lib.optionalString rocmSupport "[--model 0.6b|1.7b] "}RECORDING [ASR OPTIONS]'
        ${lib.optionalString rocmSupport "echo 'Uses ROCm with the 1.7B model by default.'"}
        echo 'Writes the transcript to stdout.'
        echo '  -S SECONDS       Segment length (default: 20)'
        echo '  -t THREADS       Inference threads (default: 4)'
        echo '  --language NAME  Force a language (default: auto-detect)'
        echo '  --list-languages Print supported languages and exit'
        exit 0
        ;;
      --list-languages)
        exec ${command} --list-languages
        ;;
    esac

    model=${if rocmSupport then large else small}
    ${lib.optionalString rocmSupport ''
      if [[ $1 == --model ]]; then
        case "''${2:-}" in
          0.6b|0.6B) model=${small} ;;
          1.7b|1.7B) model=${large} ;;
          *) echo 'qwen-asr-gpu: --model requires 0.6b or 1.7b' >&2; exit 2 ;;
        esac
        shift 2
      fi
    ''}
    recording=''${1:-}
    if [[ -z "$recording" ]]; then
      echo '${name}: expected a recording path' >&2
      exit 2
    fi
    shift
    if [[ ! -f "$recording" ]]; then
      printf '${name}: recording not found: %s\n' "$recording" >&2
      exit 1
    fi

    ${ffmpeg-headless}/bin/ffmpeg -nostdin -hide_banner -loglevel error -xerror \
      -protocol_whitelist file -i "file:$recording" -map 0:a:0 -ac 1 -ar 16000 -f s16le pipe:1 |
      OMP_NUM_THREADS="''${OMP_NUM_THREADS:-4}" \
      ${command} -d "$model" --stdin --silent -S 20 -t 4 "$@"
  '';
}
