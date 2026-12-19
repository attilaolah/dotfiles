{
  lib,
  llm-agents,
  pkgs,
  system,
  ...
}: let
  hermes = llm-agents.packages.${system}.hermes-agent;
  port = toString 37117; # port-for hermes
  host = "hermes.home.dorn.haus";

  root = "/var/lib/hermes";
  hermesHome = "${root}/.hermes";
  workspace = "${root}/workspace";

  tokenDir = "/var/lib/hermes-proxy";
  tokenFile = "${tokenDir}/session-token";
in {
  users = {
    groups.hermes = {};
    users.hermes = {
      isSystemUser = true;
      group = "hermes";
      home = root;
    };
  };

  # Hermes's auth gate is fail-closed for non-loopback public URLs. Generate a
  # host-local session token on activation and pass it to both Hermes and Caddy
  # via systemd LoadCredential so tailnet browsers open the Webapp directly
  # without a login prompt, while still rejecting unauthenticated local callers.
  system.activationScripts.hermesSessionToken = {
    deps = ["specialfs"];
    text = lib.getExe (pkgs.writeShellApplication {
      name = "generate-hermes-session-token";
      runtimeInputs = with pkgs; [
        coreutils
        openssl
      ];
      text = ''
        install -d -m 0700 -o root -g root ${lib.escapeShellArg tokenDir}
        if [ ! -s ${lib.escapeShellArg tokenFile} ]; then
          tmp="$(mktemp ${lib.escapeShellArg "${tokenDir}/.session-token.XXXXXX"})"
          openssl rand -base64 32 | tr '+/' '-_' | tr -d '=\n' > "$tmp"
          install -m 0400 -o root -g root "$tmp" ${lib.escapeShellArg tokenFile}
          rm -f "$tmp"
        fi
      '';
    });
  };

  systemd.services = {
    caddy.serviceConfig.LoadCredential = [
      "hermes-session-token:${tokenFile}"
    ];

    hermes = {
      description = "Hermes Agent gateway and webapp";
      wantedBy = ["multi-user.target"];
      wants = ["network-online.target"];
      after = [
        "network-online.target"
        "headroom.service"
      ];

      path = with pkgs; [
        bashInteractive
        coreutils
        curl
        findutils
        gawk
        git
        gnugrep
        gnused
        hermes
        jq
        ripgrep
      ];

      environment = {
        HOME = root;
        HERMES_HOME = hermesHome;
        HERMES_DASHBOARD_PUBLIC_URL = "https://${host}";
        HERMES_DASHBOARD_SESSION_TOKEN = "file:%d/session-token";
        SHELL = lib.getExe pkgs.bashInteractive;
        XDG_CONFIG_HOME = "${root}/config";
        XDG_CACHE_HOME = "${root}/cache";
        XDG_DATA_HOME = "${root}/data";
        XDG_STATE_HOME = "${root}/state";
        SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
        NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
      };

      serviceConfig = {
        User = "hermes";
        Group = "hermes";
        LoadCredential = ["session-token:${tokenFile}"];
        StateDirectory = [
          "hermes"
          "hermes/.hermes"
          "hermes/workspace"
        ];
        StateDirectoryMode = "0700";
        WorkingDirectory = workspace;

        ExecStart = lib.escapeShellArgs [
          (lib.getExe hermes)
          "gateway"
          "run"
          "--replace"
          "--external-supervisor"
          "--listen"
          "[::1]:${port}"
        ];
        ExecReload = "${pkgs.coreutils}/bin/kill -USR1 $MAINPID";

        Restart = "on-failure";
        RestartSec = 5;
        RestartForceExitStatus = 75;
        SuccessExitStatus = 75;
        RestartPreventExitStatus = 78;
        KillMode = "mixed";
        KillSignal = "SIGTERM";
        TimeoutStopSec = 60;
        LimitNOFILE = 65536;

        # Drop all privileges and capabilities.
        NoNewPrivileges = true;
        CapabilityBoundingSet = "";
        AmbientCapabilities = "";
        RestrictSUIDSGID = true;
        LockPersonality = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        UMask = "0077";

        # Bare-metal filesystem and /dev jailing; /nix/store remains read-only.
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        DevicePolicy = "closed";
        InaccessiblePaths = [
          "/srv"
          "/mnt"
          "-/boot"
          "-/ftp"
          "-/media"
          "-/nix/var/nix/daemon-socket"
          "-/run/docker.sock"
          "-/run/podman"
        ];

        # Kernel, procfs, and IPC isolation.
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectClock = true;
        ProtectHostname = true;
        ProtectProc = "invisible";
        PrivateIPC = true;
        RemoveIPC = true;

        # Allow internet and localhost networking while filtering syscalls.
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
          "AF_NETLINK"
        ];
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
          "~@mount"
          "~@module"
          "~@raw-io"
          "~@reboot"
          "~@swap"
          "~@clock"
          "~@cpu-emulation"
          "~@obsolete"
          "~@debug"
        ];
      };
    };
  };
}
