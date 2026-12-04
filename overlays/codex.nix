final: prev: let
  github-tags = ["openai/codex" "0.174.0"]; # extractVersion=^rust-v(?<version>.*)$
  hash-src = "sha256-JkvW9yFohZqonbZNXoyEdsf7Sg1fEH7s1EmZZTN+l90=";
  hash-cargo-deps = "sha256-5xsIONz9mIts27e/116pwa2e+zsQnvFSW6zQsFcJYwk=";
  version = builtins.elemAt github-tags 1;
in {
  codex = prev.codex.overrideAttrs (_: let
    src = import ./lib/fetch_from_github_tuple.nix prev {
      inherit github-tags hash-src;
      rev = "rust-v${version}";
    };
  in {
    inherit version src;
    cargoHash = hash-cargo-deps;
    cargoDeps = prev.rustPlatform.fetchCargoVendor {
      inherit src;
      cargoRoot = "codex-rs";
      hash = hash-cargo-deps;
    };
  });
}
