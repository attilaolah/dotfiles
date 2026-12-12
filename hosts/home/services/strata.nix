{
  config,
  lib,
  nur-xddxdd,
  pkgs,
  ...
}: let
  # Use this host's CUDA package set and capabilities.
  strata = (pkgs.extend nur-xddxdd.overlays.inSubTree).nur-xddxdd.strata;
  port = toString 34490; # port-for strata

  root = "/var/lib/strata";
  subdir = dir: lib.escapeShellArg "${root}/${dir}";
  profile = "${root}/terminal/strata-qwen4-35b-a3b-gsq-rco-iq3_xxs.json";
  env = {
    HOME = root;
    XDG_DATA_HOME = "/var/lib";
    XDG_CONFIG_HOME = subdir "config";
    XDG_CACHE_HOME = subdir "cache";
    XDG_STATE_HOME = subdir "state";
    STRATA_COMPONENTS_DIR = subdir "components";
    STRATA_NO_HANDOVER = "1";
    STRATA_ALLOWED_HOSTS = "strata.home.dorn.haus";
    # Strata's telemetry loads NVML via ctypes.CDLL("libnvidia-ml.so.1"); the driver must be on the
    # loader's search path, not just PATH (runtimeInputs only extends PATH).
    LD_LIBRARY_PATH = lib.makeLibraryPath [config.hardware.nvidia.package];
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
      description = "Strata: Qwen4 local inference engine";
      wantedBy = ["multi-user.target"];
      unitConfig.ConditionPathExists = profile;
      environment = env // {STRATA_NO_ACQUIRE = "1";};
      serviceConfig =
        common
        // {
          ExecStart = lib.getExe (pkgs.writeShellApplication {
            name = "strata-serve";
            runtimeInputs =
              runtime
              ++ [
                (pkgs.python3.withPackages (ps:
                  with ps; [
                    jinja2
                    numpy
                    packaging
                    pillow
                    psutil
                    pyyaml
                    regex
                    requests
                    textual
                    tqdm
                    truststore
                    zstandard
                  ]))
              ];
            text = ''
              exec python3 ${strata}/share/strata/terminal/strata.py serve \
                --profile ${lib.escapeShellArg profile} \
                --host ::1 --port ${port}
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
