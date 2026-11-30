final: prev: let
  github-tags = ["Daghis/teamcity-mcp" "2.16.1"]; # extractVersion=^teamcity-mcp-v(?<version>.*)$
  hash-src = "sha256-gJb2FYr4YjaVf0gOg9K5BLQk4CehMxRBuME/ZkGV81g=";
  hash-npm-deps = "sha256-mM9Na2tD3ZzetIsbojelNTHLmxlSKIZ07KWngVJr9RE=";
  version = builtins.elemAt github-tags 1;
in {
  teamcity-mcp = prev.buildNpmPackage {
    pname = "teamcity-mcp";
    inherit version;

    src = import ./lib/fetch_from_github_tuple.nix prev {
      inherit github-tags hash-src;
      rev = "teamcity-mcp-v${version}";
    };

    npmDepsHash = hash-npm-deps;
    doCheck = true;
    doInstallCheck = true;
    checkPhase = ''
      runHook preCheck
      npm run test -- --runInBand
      runHook postCheck
    '';

    nativeInstallCheckInputs = [prev.versionCheckHook];
    versionCheckProgram = "${placeholder "out"}/bin/teamcity-mcp";
    meta = {
      description = "MCP server for TeamCity";
      homepage = "https://github.com/Daghis/teamcity-mcp";
      license = prev.lib.licenses.mit;
      mainProgram = "teamcity-mcp";
    };
  };
}
