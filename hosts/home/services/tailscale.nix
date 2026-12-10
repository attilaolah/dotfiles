{
  services.tailscale = {
    enable = true;
    extraUpFlags = [
      "--accept-routes"
      # Makes tailscaled claim port 22 on the tailnet IP (netstack interception), so connections arriving over the
      # tailnet are authenticated by Tailscale identities instead of authorized_keys.
      # LAN/other-interface traffic still goes to services.openssh.
      "--ssh"
    ];
    # Changes to the extra set flags require manual operator cutover.
    # This is intentional to allow a smooth, planned cutover when applying the config.
    extraSetFlags = ["--shields-up=false"];
  };

  # util-linux login uses the remote PAM service when Tailscale SSH passes -h.
  security.pam.services.remote.text = ''
    auth include login
    account include login
    password include login
    session include login
  '';
}
