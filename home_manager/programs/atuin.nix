{lib, ...}: {
  programs.atuin = {
    enable = true;
    daemon.enable = true;
    enableFishIntegration = true;
    flags = ["--disable-up-arrow"];
    settings = {
      dialect = "uk";
      style = "full";
      invert = true;
      enter_accept = true;
      show_numeric_shortcuts = false;
      workspaces = true;
      sync.records = true;
      output = {
        enabled = true;
        # Simple addition to Atuin's default filters.
        # Regular expressions are deliberately kept over-zealous and simple.
        command_filter = map (cmd: "\\b${lib.concatStringsSep "\\b.*\\s+" (lib.splitString " " cmd)}\\b") [
          "clan vars get"
          "pwgen"
          "sops (-d|(--)?decrypt)"
          "xkcdpass"
        ];
      };
      stats = {
        common_subcommands = [
          "bun"
          "cargo"
          "clan"
          "devenv"
          "direnv"
          "docker"
          "flux"
          "gh"
          "git"
          "helm"
          "kubectl"
          "nix"
          "nom"
          "npm"
          "podman"
          "ruff"
          "systemctl"
          "task"
          "uv"
          "zig"
        ];
        common_prefix = ["sudo"];
      };
      threads.capture = true;
      theme.name = "catppuccin-mocha-mauve";
    };
  };
}
