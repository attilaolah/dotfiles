{
  lib,
  pkgs,
  ...
}: {
  home.file = let
    toINI = lib.generators.toINI {};
  in
    {
      ".sops.yaml".text = lib.generators.toYAML {} {
        creation_rules = [
          {pgp = "BF2E475974D388E0E30C960407E6C0643FD142C3";}
        ];
      };
      ".ssh/config".text = ''
        # Force GPG-agent's pinentry to use the current tmux pane.
        Match host * exec "gpg-connect-agent UPDATESTARTUPTTY /bye"

        Host unlock-home
          HostName 192.168.0.2
          Port 2222
          User root
          RequestTTY yes
          RemoteCommand systemd-tty-ask-password-agent
      '';
      ".subversion/config".text = toINI {
        auth = {
          store-passwords = "yes";
          store-auth-creds = "yes";
          password-stores = "gpg-agent";
        };
      };
      ".subversion/servers".text = toINI {
        global.store-passwords = "yes";
      };
    }
    // lib.attrsets.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      "Library/KeyBindings/DefaultKeyBinding.dict".text = builtins.readFile ./default_key_binding.dict;
    };
}
