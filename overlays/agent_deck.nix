final: prev: let
  github-tags = ["asheshgoplani/agent-deck" "1.16.46"]; # extractVersion=^v(?<version>.*)$
  hash-src = "sha256-OjxunyXi7+yIzf4NehdImgqJiT+PjV6tBXbx7DbltKk=";
  hash-vendor = "sha256-4/rlOh8+4XE/hCdAJp5BBWCH1w3bvD49LmcE2AiIKwk=";
  version = builtins.elemAt github-tags 1;
in {
  agent-deck = prev.buildGoLatestModule {
    pname = "agent-deck";
    inherit version;

    src = import ./lib/fetch_from_github_tuple.nix prev {
      inherit github-tags hash-src;
      rev = "v${version}";
    };

    patches = [./agent_deck/tests.patch];

    vendorHash = hash-vendor;
    subPackages = ["cmd/agent-deck"];
    doCheck = true;
    doInstallCheck = true;

    # The upstream suite marks subprocess and external-service tests as short.
    checkFlags = [
      "-short"
      "-skip"
      "^(${
        # Timing-sensitive wall-clock and XNU race tests.
        prev.lib.concatStringsSep "|" ([
            "TestBuild1000SessionsWithTraceDBWithinBudget"
            "TestBuild1000SessionsWithinBudget"
            "TestDivert_ConcurrentWritersAndChildren"
            "TestEngineFailingFollowKeepsPolling"
            "TestEngineMirrorStopsOnTransport"
            "TestInstallTickCancellationPreservesNonce"
            "TestOutputBatchThroughput"
          ]
          ++ prev.lib.optionals prev.stdenv.hostPlatform.isDarwin [
            "TestEngineRetriesFollowLater"
            "TestPiWakeSocket_WriteFailureAfterDialIsCommittedNeverUnavailable"
            "TestSpoolAppendMedianUnderOneMillisecond"
          ])
      })$"
    ];
    checkPhase = ''
      runHook preCheck
      export GOFLAGS=''${GOFLAGS//-trimpath/}
      # The fake vault inherits the production vault's deliberately restricted PATH.
      # Use store paths for its utilities without changing the environment under test.
      substituteInPlace internal/ask/helpers_test.go \
        --replace-fail 'env >>' '${prev.lib.getExe' prev.coreutils "env"} >>' \
        --replace-fail "| tr '/' '_'" "| ${prev.lib.getExe' prev.coreutils "tr"} '/' '_'" \
        --replace-fail 'then cat >&2' 'then ${prev.lib.getExe' prev.coreutils "cat"} >&2' \
        --replace-fail 'cat > "$store/$n"' '${prev.lib.getExe' prev.coreutils "cat"} > "$store/$n"'
      # Avoid /bin/sh and /bin/bash in test scripts (e.g. macOS Bash 3.2 or missing /bin/bash in sandbox).
      patchShebangs internal/provider/testdata examples/providers/docker/sandbox-setup.sh
      ${prev.lib.optionalString prev.stdenv.hostPlatform.isDarwin ''
        # Darwin's regcomp(3) enforces RE_DUP_MAX = 255, rejecting {20,4096}.
        substituteInPlace examples/providers/docker/sandbox-setup.sh \
          --replace-fail '{20,4096}' '{20,255}'
      ''}
      # On Darwin /tmp is a symlink to /private/tmp. The recall readers canonicalize discovered paths, while these
      # tests retain their t.TempDir paths for database lookups; use the canonical location.
      export TMPDIR=${
        if prev.stdenv.hostPlatform.isDarwin
        then "/private/tmp"
        else "/tmp"
      }
      export HOME="$(mktemp -d)"
      export XDG_CACHE_HOME="$HOME/.cache"
      export XDG_CONFIG_HOME="$HOME/.config"
      export XDG_DATA_HOME="$HOME/.local/share"
      export XDG_STATE_HOME="$HOME/.local/state"
      mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME"

      # These packages require FHS paths, downloaded toolchains, live terminal services, or timing-sensitive streams.
      go test $checkFlags $(go list ./... | grep -Ev '/(${prev.lib.concatStringsSep "|" [
        "cmd/agent-deck"
        "conductor"
        "internal/core/daemon"
        "internal/git"
        "internal/session"
        "internal/tmux"
        "internal/tuitest"
        "internal/ui"
        "internal/web"
        "scripts"
        "tools/funccheck"
        "tools/visualcheck"
      ]})$')
      runHook postCheck
    '';
    nativeCheckInputs = with prev;
      [
        git
        lsof
        openssh
        procps
        tmux
      ]
      ++ prev.lib.optionals prev.stdenv.hostPlatform.isDarwin [
        # Unattended update readiness tests run `launchctl print gui/<uid>`,
        # which cannot reach a user GUI launchd domain inside the Nix sandbox.
        (writeShellScriptBin "launchctl" "")
      ];

    nativeInstallCheckInputs = [prev.versionCheckHook];
    versionCheckProgram = "${placeholder "out"}/bin/agent-deck";
  };
}
