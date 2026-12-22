{pkgs, ...}: {
  programs.gpg = {
    enable = true;
    package = pkgs.gnupg_25_experimental;
    mutableKeys = false;
    mutableTrust = false;
    publicKeys = [
      {
        # gpg --armor --export 0x07E6C0643FD142C3
        source = ./public_keys/main.asc;
        trust = "ultimate";
      }
      {
        # https://github.com/web-flow.gpg
        source = ./public_keys/github.com/web_flow.gpg.asc;
        trust = "full";
      }
    ];
    settings.default-key = "07E6C0643FD142C3";
  };
}
