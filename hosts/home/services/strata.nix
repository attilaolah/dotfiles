{
  config,
  lib,
  nur-xddxdd,
  pkgs,
  ...
}: let
  # Use this host's CUDA package set and capabilities, not NUR's pinned nixpkgs.
  strata = (pkgs.extend nur-xddxdd.overlays.inSubTree).nur-xddxdd.strata;
  root = "/var/lib/strata";
  port = 34491;
  profile = "${root}/terminal/strata-qwen4-35b-a3b-gsq-rco-iq3_xxs.json";
  python = pkgs.python3.withPackages (ps:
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
    ]);
  env = ''
    export XDG_DATA_HOME=/var/lib
    export XDG_CONFIG_HOME=${lib.escapeShellArg "${root}/config"}
    export XDG_CACHE_HOME=${lib.escapeShellArg "${root}/cache"}
    export XDG_STATE_HOME=${lib.escapeShellArg "${root}/state"}
    export STRATA_COMPONENTS_DIR=${lib.escapeShellArg "${root}/components"}
    export STRATA_NO_HANDOVER=1
  '';
  setup = pkgs.writeShellScript "strata-setup" ''
    set -eu
    ${env}
    exec ${lib.getExe strata} --setup --yes --no-start \
      --family qwen4-35b-a3b --model GSQ-RCO-IQ3_XXS \
      --context 262144 --mtp on --port ${toString port} \
      --data-dir ${lib.escapeShellArg "${root}/data"} \
      --gguf-dir ${lib.escapeShellArg "${root}/input"} "$@"
  '';
  cli = pkgs.writeShellScript "strata-serve" ''
    set -eu
    ${env}
    export STRATA_NO_ACQUIRE=1
    exec ${python}/bin/python3 ${strata}/share/strata/terminal/strata.py "$@"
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
    path = [pkgs.coreutils config.hardware.nvidia.package];
    environment.HOME = root;
    serviceConfig =
      common
      // {
        Type = "oneshot";
        ExecStart = setup;
        TimeoutStartSec = 0;
      };
  };

  systemd.services.strata = {
    description = "Strata: Qwen4 local inference engine";
    wantedBy = ["multi-user.target"];
    unitConfig.ConditionPathExists = profile;
    path = [pkgs.coreutils config.hardware.nvidia.package];
    environment.HOME = root;
    serviceConfig =
      common
      // {
        ExecStart = "${cli} serve --profile ${profile} --host 127.0.0.1 --port ${toString port}";
        Restart = "on-failure";
        RestartSec = 10;
        ProtectSystem = "strict";
        ProtectHome = true;
      };
  };
}
