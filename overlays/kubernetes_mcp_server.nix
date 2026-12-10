final: prev: let
  github-tags = ["containers/kubernetes-mcp-server" "0.2.0"]; # extractVersion=^v(?<version>.*)$
  hash-src = "sha256-e2foz4Gx2kQIvK3hnn0Fn9kOZBwpHnm6kUR6ycGhOiM=";
  hash-vendor = "sha256-Ati8jQsSGcyeLQYItrO8tgAcv7HZoKVglJ/m8vSRK/8=";
  version = builtins.elemAt github-tags 1;
in {
  kubernetes-mcp-server = prev.buildGoLatestModule {
    pname = "kubernetes-mcp-server";
    inherit version;

    src = import ./lib/fetch_from_github_tuple.nix prev {
      inherit github-tags hash-src;
      rev = "v${version}";
    };

    vendorHash = hash-vendor;
    subPackages = ["cmd/kubernetes-mcp-server"];
    ldflags = ["-X github.com/containers/kubernetes-mcp-server/pkg/version.Version=v${version}"];
    checkPhase = ''
      runHook preCheck
      export GOFLAGS=''${GOFLAGS//-trimpath/}
      # Kiali discovery tests assume DNS failures are not temporary, unlike in the sandbox.
      go test $checkFlags -skip '^TestHasKiali_DiscoverFromCR$' $(
        go list ./... |
        # Starts an envtest control plane and downloads its binaries.
        grep -v '/pkg/mcp$'
      )
      runHook postCheck
    '';

    doInstallCheck = true;
    nativeInstallCheckInputs = [prev.versionCheckHook];

    meta = {
      description = "MCP server for Kubernetes";
      homepage = "https://github.com/containers/kubernetes-mcp-server";
      license = prev.lib.licenses.asl20;
      mainProgram = "kubernetes-mcp-server";
    };
  };
}
