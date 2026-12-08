{
  lib,
  pkgs,
  ...
}: let
  port = toString 10985; # port-for headroom
  strata = "http://127.0.0.1:34490"; # port-for strata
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
    };
    serviceConfig = {
      DynamicUser = true;
      StateDirectory = "headroom";
      WorkingDirectory = dir;
      ExecStart = "${lib.getExe pkgs.headroom} proxy --host 127.0.0.1 --port ${port} --openai-api-url ${strata} --anthropic-api-url ${strata}";
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
    };
  };
}
