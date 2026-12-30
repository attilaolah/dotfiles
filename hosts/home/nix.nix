{
  lib,
  pkgs,
  ...
}: {
  assertions = [
    {
      assertion = lib.versionOlder pkgs.nix.version "2.37";
      message = "default pkgs.nix is now ${pkgs.nix.version}; check if pinning nix.package is still needed";
    }
  ];

  nix = {
    # Use nixVersions.git until mainline Nix releases support SHA-256 Git flake inputs.
    package = pkgs.nixVersions.git;

    settings = {
      experimental-features = [
        "flakes"
        "nix-command"
      ];

      trusted-users = ["root" "@wheel"];
      extra-substituters = [
        "https://devenv.cachix.org" # devenv.sh
        "https://nixpkgs-python.cachix.org" # devenv.sh python
      ];
      trusted-public-keys = [
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU="
      ];
    };
  };
}
