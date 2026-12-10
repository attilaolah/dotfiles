final: prev: let
  github-tags = ["DeusData/codebase-memory-mcp" "0.13.0"];
  hash-src = "sha256-6CSD2sSnqUklUjlt4/u3oY30Dlm+H9P3w+xPY7FIiZQ=";
  hash-npm-deps = "sha256-xTTcRqodgxO3lB7NhxEkQTfHxNbvg5yBGuo7nPO3HlE=";
  version = builtins.elemAt github-tags 1;

  src = import ./lib/fetch_from_github_tuple.nix prev {
    inherit github-tags hash-src;
    rev = "v${version}";
  };
in {
  codebase-memory-mcp = prev.codebase-memory-mcp.overrideAttrs (old: {
    inherit src version;
    npmDeps = prev.fetchNpmDeps {
      inherit src;
      sourceRoot = "${src.name}/${old.npmRoot}";
      hash = hash-npm-deps;
    };
  });
}
