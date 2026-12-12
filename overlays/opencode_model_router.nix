final: prev: let
  github-tags = ["marco-jardim/opencode-model-router" "2.17.0"]; # extractVersion=^v(?<version>.*)$
  hash-src = "sha256-qzJk/AvQKa9dbwvjWCd/2AY9ri581jrG77iV/BDAHNU=";
  hash-npm-deps = "sha256-lLz2wgPfWfIrKXaMB3XCs7pgiMBfHKoSuxK/2DXjIQk=";
  version = builtins.elemAt github-tags 1;

  # Nixpkgs' full Node package links bin/node to nodejs-slim.
  # Copy the executable into the package that carries npm so process.execPath and npm have the same prefix.
  nodejs = prev.runCommand "nodejs-with-npm-${prev.nodejs.version}" {inherit (prev.nodejs) meta python version;} ''
    mkdir -p "$out/bin" "$out/lib/node_modules"
    cp ${prev.lib.getExe prev.nodejs-slim} "$out/bin/node"
    cp -R ${prev.nodejs}/lib/node_modules/npm "$out/lib/node_modules/npm"
    ln -s ../lib/node_modules/npm/bin/npm-cli.js "$out/bin/npm"
  '';
in {
  opencode-model-router = prev.buildNpmPackage {
    pname = "opencode-model-router";
    inherit nodejs version;

    src = import ./lib/fetch_from_github_tuple.nix prev {
      inherit github-tags hash-src;
      rev = "v${version}";
    };

    patches = [
      # This worker was killed in the Darwin sandbox; the Linux sandbox can run it.
      # Vitest project configuration overrides CLI --exclude arguments.
      ./opencode_model_router/nix_sandbox_test_exclusions.patch
      # Linux needs the Nix ps; Darwin needs BSD-compatible identity columns from /bin/ps.
      (prev.replaceVars ./opencode_model_router/nix_sandbox_ps.patch {
        ps =
          if prev.stdenv.hostPlatform.isLinux
          then prev.lib.getExe' prev.procps "ps"
          else "/bin/ps";
      })
      # Keep exact executor-home denies on both case-sensitive and case-folding volumes.
      ./opencode_model_router/case_folding_test_assertions.patch
      # The branch restart test needs a Git checkout, but the fetched source is an archive.
      ./opencode_model_router/nix_sandbox_restart.patch
      # A closed Git is not proof its fsmonitor hook exited; verify before retiring the cleanup record.
      ./opencode_model_router/exited_hook_cleanup.patch
    ];

    npmDepsHash = hash-npm-deps;
    dontNpmBuild = true;
    doCheck = true;
    # The classifier recognizes /tmp as an absolute external path; /build would break path fixtures.
    # A private child keeps test sentinels away from arbitrary entries in the shared /tmp root.
    # Nix's npm hook puts the build PATH before a script's local node_modules/.bin; nested fixtures need their own bins.
    # The tests generate fake Vitest scripts after patchShebangs has run, so their shebang strings need substitution.
    preCheck = ''
      tmpdir="$(mktemp -d /tmp/opencode-model-router.XXXXXX)"
      export TMPDIR="$(cd -P "$tmpdir" && pwd)"
      export npm_config_cache="$TMPDIR/npm-cache"
      mkdir -p "$npm_config_cache"
      # Retain the capability guard for builders whose host-dependency allowlist still denies /bin/ps.
      export OMR_NIX_BUILD=1

      export GIT_AUTHOR_NAME="nix builder"
      export GIT_AUTHOR_EMAIL="builder@nix.localhost"
      export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
      export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

      unset NIX_NODEJS_BUILDNPMPACKAGE

      substituteInPlace test/unit/run-summary.test.ts test/unit/answer-dedup.test.ts \
        --replace-fail '#!/bin/sh' '#!${prev.runtimeShell}'
    '';
    checkPhase = ''
      runHook preCheck
      ${prev.lib.getExe nodejs} ${nodejs}/lib/node_modules/npm/bin/npm-cli.js run test -- \
        --maxWorkers=1 \
        --no-file-parallelism
      runHook postCheck
    '';
    nativeCheckInputs = with prev; [
      git
      nodejs
      # exec.test.ts uses ps from PATH to check inherited scheduling priority.
      procps
    ];
    passthru.plugin = "${final.opencode-model-router}/lib/node_modules/opencode-model-router";

    meta = {
      description = "OpenCode plugin that routes tasks to tiered subagents based on complexity";
      homepage = "https://github.com/marco-jardim/opencode-model-router";
      license = prev.lib.licenses.gpl3Only;
    };
  };
}
