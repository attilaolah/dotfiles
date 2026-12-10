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
}
