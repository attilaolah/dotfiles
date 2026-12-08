{
  config,
  lib,
  nur-xddxdd,
  pkgs,
  ...
}: let
  # Use this host's CUDA package set and capabilities.
  strata = (pkgs.extend nur-xddxdd.overlays.inSubTree).nur-xddxdd.strata;
  port = 34491; # port-for strata

  root = "/var/lib/strata";
  profile = "${root}/terminal/strata-qwen4-35b-a3b-gsq-rco-iq3_xxs.json";
  env = ''
    export XDG_DATA_HOME=/var/lib
    export XDG_CONFIG_HOME=${lib.escapeShellArg "${root}/config"}
    export XDG_CACHE_HOME=${lib.escapeShellArg "${root}/cache"}
    export XDG_STATE_HOME=${lib.escapeShellArg "${root}/state"}
    export STRATA_COMPONENTS_DIR=${lib.escapeShellArg "${root}/components"}
    export STRATA_NO_HANDOVER=1
  '';
  common = {
    User = "strata";
    Group = "strata";
    StateDirectory = "strata";
    StateDirectoryMode = "0750";
    NoNewPrivileges = true;
    PrivateTmp = true;
  };
in {
  users.groups.strata = {};
  users.users.strata = {
    isSystemUser = true;
    group = "strata";
    home = root;
  };

  # Run once after placing the GGUFs in input/; no downloads or preparation on service start.
  systemd.services.strata-setup = {
    description = "Prepare Strata Qwen4 ISTA model";
    environment.HOME = root;
    serviceConfig =
      common
      // {
        Type = "oneshot";
        ExecStart = lib.getExe (pkgs.writeShellApplication {
          name = "strata-setup";
          runtimeInputs = [
            config.hardware.nvidia.package
            pkgs.coreutils
            strata
          ];
          text = ''
            ${env}
            exec strata --setup --yes --no-start \
              --family qwen4-35b-a3b --model GSQ-RCO-IQ3_XXS \
              --context 262144 --mtp on --port ${toString port} \
              --data-dir ${lib.escapeShellArg "${root}/data"} \
              --gguf-dir ${lib.escapeShellArg "${root}/input"} "$@"
          '';
        });
        TimeoutStartSec = 0;
      };
  };

  systemd.services.strata = {
    description = "Strata: Qwen4 local inference engine";
    wantedBy = ["multi-user.target"];
    unitConfig.ConditionPathExists = profile;
    environment.HOME = root;
    serviceConfig =
      common
      // {
        ExecStart = "${lib.getExe (pkgs.writeShellApplication {
          name = "strata-serve";
          runtimeInputs = [
            config.hardware.nvidia.package
            pkgs.coreutils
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
            ${env}
            export STRATA_NO_ACQUIRE=1
            exec python3 ${strata}/share/strata/terminal/strata.py "$@"
          '';
        })} serve --profile ${profile} --host 127.0.0.1 --port ${toString port}";
        Restart = "on-failure";
        RestartSec = 10;
        ProtectSystem = "strict";
        ProtectHome = true;
      };
  };
}
