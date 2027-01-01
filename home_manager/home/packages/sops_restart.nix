{
  config,
  lib,
  pkgs,
  ...
}:
pkgs.writeShellApplication {
  name = "sops-restart";
  runtimeInputs = with pkgs;
    [
      config.programs.gpg.package
      sops
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [systemd]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [coreutils];
  text = ''
    gpg-connect-agent UPDATESTARTUPTTY /bye >/dev/null 2>/dev/null

    SOPS_GPG_EXEC=${lib.escapeShellArg (lib.getExe' config.programs.gpg.package "gpg")} \
      sops -d ${lib.escapeShellArg "${config.sops.defaultSopsFile}"} >/dev/null

    ${
      if pkgs.stdenv.hostPlatform.isDarwin
      then ''launchctl kickstart -k "gui/$(id -u)/org.nix-community.home.sops-nix"''
      else "systemctl --user restart sops-nix.service"
    }
  '';
}
