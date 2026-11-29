final: prev: let
  github-tags = ["google-antigravity/antigravity-cli" "1.5.20"];
  hash-src-aarch64-darwin = "sha256-NhsmsUJYkAIuU9OMitV0T+dp6th8weyBxyLyyNHufS4=";
  hash-src-aarch64-linux = "sha256-VhaUcVZX/40+eQ/XI94KXovmJOlfi4OfFxy6/fM0q5s=";
  hash-src-x86_64-darwin = "sha256-V/JNcGjPSfAjdZo/kwzZqrxA6XO3VNMA0qcZG77B4To=";
  hash-src-x86_64-linux = "sha256-einVWf7YlkcahG4GcCPu6E5L7WBlTx3QyeAPcGcVZes=";
  version = builtins.elemAt github-tags 1;
in {
  antigravity-cli = prev.antigravity-cli.overrideAttrs (old: let
    sources = prev.lib.mapAttrs (system: source:
      prev.fetchurl (source
        // {
          url = let
            platform = import ./lib/platform.nix system;
          in "https://github.com/google-antigravity/antigravity-cli/releases/download/${version}/agy_cli_${platform.platform}_${platform.arch}.tar.gz";
        })) {
      x86_64-linux.hash = hash-src-x86_64-linux;
      aarch64-linux.hash = hash-src-aarch64-linux;
      aarch64-darwin.hash = hash-src-aarch64-darwin;
      x86_64-darwin.hash = hash-src-x86_64-darwin;
    };
  in {
    inherit version;
    src =
      sources.${prev.stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${prev.stdenv.hostPlatform.system}");
    sourceRoot = ".";
    passthru = (old.passthru or {}) // {inherit sources;};
  });
}
