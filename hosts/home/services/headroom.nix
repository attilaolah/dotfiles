{
  lib,
  pkgs,
  ...
}: let
  port = toString 10985; # port-for headroom
  strata = "http://[::1]:34490"; # port-for strata
  dir = "/var/lib/headroom";
in {
  systemd.services.headroom = {
    description = "Headroom proxy for Strata";
    wantedBy = ["multi-user.target"];
    wants = ["strata.service"];
    after = ["strata.service"];
    environment = {
      HOME = dir;
      DO_NOT_TRACK = "1";

      HEADROOM_MEMORY_INJECTION_MODE = "disabled";
      HEADROOM_MODEL_LIMITS = builtins.toJSON {
        openai.context_limits.qwen4-35b-a3b-gsq-rco-iq3_xxs = 1024 * 256;
      };
      HEADROOM_OFFLINE = "1";
      HEADROOM_TELEMETRY = "on";
    };
    serviceConfig = {
      DynamicUser = true;
      StateDirectory = "headroom";
      WorkingDirectory = dir;
      ExecStart = builtins.concatStringsSep " " [
        (lib.getExe pkgs.headroom)
        "proxy"
        "--host=::1"
        "--port=${port}"
        "--openai-api-url=${strata}"
        "--anthropic-api-url=${strata}"
      ];
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
    };
  };
}
