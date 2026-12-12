{
  config,
  lib,
  nur-ataraxiasjel,
  nur-xddxdd,
  pkgs,
  ...
}: let
  # Use this host's CUDA package set and capabilities.
  strata = (pkgs.extend nur-xddxdd.overlays.inSubTree).nur-xddxdd.strata;
  # Experiment: serve RustingStrata under the same service name, port and
  # consumers (headroom, caddy) in place of Strata. Revert with git if it fails.
  rustingstrata = (pkgs.extend nur-ataraxiasjel.overlays.default).rustingstrata;
  port = toString 34490; # port-for strata

  root = "/var/lib/strata";
  subdir = dir: lib.escapeShellArg "${root}/${dir}";
  ggufDir = "${root}/input"; # GGUFs strata-setup downloads
  # Same context as Strata ran with; Q8 KV keeps the cache small enough to
  # share an 8 GB card with the expert cache. Lower ctx if VRAM runs tight.
  ctx = toString (1024 * 256);
  env = {
    HOME = root;
    XDG_DATA_HOME = "/var/lib";
    XDG_CONFIG_HOME = subdir "config";
    XDG_CACHE_HOME = subdir "cache";
    XDG_STATE_HOME = subdir "state";
    STRATA_COMPONENTS_DIR = subdir "components";
    STRATA_NO_HANDOVER = "1";
    STRATA_ALLOWED_HOSTS = "strata.home.dorn.haus";
  };
  common = {
    User = "strata";
    Group = "strata";
    StateDirectory = "strata";
    StateDirectoryMode = "0750";
    NoNewPrivileges = true;
    PrivateTmp = true;
  };
  runtime = [
    config.hardware.nvidia.package
    pkgs.coreutils
  ];
in {
  users = {
    groups.strata = {};
    users.strata = {
      isSystemUser = true;
      group = "strata";
      home = root;
    };
  };

  # After placing the GGUFs in input/, run:
  #   systemctl start strata-setup.service
  #   systemctl start strata.service
  # No downloads or preparation on service start.
  systemd.services = {
    strata = {
      description = "Strata: Qwen4 local inference engine (RustingStrata)";
      wantedBy = ["multi-user.target"];
      unitConfig.ConditionPathExists = ggufDir;
      environment = env // {STRATA_NO_ACQUIRE = "1";};
      serviceConfig =
        common
        // {
          ExecStart = lib.getExe (pkgs.writeShellApplication {
            name = "strata-serve";
            runtimeInputs =
              runtime
              ++ [
                pkgs.findutils
                rustingstrata
              ];
            text = ''
              # The CUDA backend needs NVRTC, which the driver bundles but
              # RustingStrata does not search for; without it, it falls back
              # to Vulkan.
              nvrtc=$(find ${config.hardware.nvidia.package}/lib -maxdepth 1 -name 'libnvrtc.so*' -print -quit)
              [ -n "$nvrtc" ] && export STRATA_NVRTC="$nvrtc"
              export LD_LIBRARY_PATH=${config.hardware.nvidia.package}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

              # The MTP sidecar strata-setup may download beside the model is not the model file.
              model=$(find ${ggufDir} -maxdepth 1 -name '*.gguf' ! -iname '*mtp*' | sort | head -n1)
              if [ -z "$model" ]; then
                echo "No GGUF in ${ggufDir}; run strata-setup.service first." >&2
                exit 1
              fi
              exec rustingstrata serve --model "$model" --gpu \
                --ctx ${ctx} --kv q8 --mtp 1 \
                --addr "[::1]:${port}"
            '';
          });
          Restart = "on-failure";
          RestartSec = 10;
          ProtectSystem = "strict";
          ProtectHome = true;
        };
    };

    strata-setup = {
      description = "Prepare Strata Qwen4 ISTA model";
      environment = env;
      serviceConfig =
        common
        // {
          Type = "oneshot";
          ExecStart = lib.getExe (pkgs.writeShellApplication {
            name = "strata-setup";
            runtimeInputs = runtime ++ [strata];
            text = ''
              exec strata --setup --yes --no-start \
                --family qwen4-35b-a3b \
                --model GSQ-RCO-IQ3_XXS \
                --data-dir ${subdir "data"} \
                --gguf-dir ${subdir "input"} \
                --mtp on \
                --context ${toString (1024 * 256)} \
                --port ${port}
            '';
          });
          TimeoutStartSec = 0;
        };
    };
  };
}
