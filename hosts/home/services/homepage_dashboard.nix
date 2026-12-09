{
  services.homepage-dashboard = {
    enable = true;
    listenPort = 43461; # port-for homepage
    # Default only allows localhost:8082; Caddy forwards the real Host header.
    allowedHosts = "home.dorn.haus";
  };

  # Bind to the IPv6 loopback only. Replace with
  # services.homepage-dashboard.listenAddress = "::1"; once
  # https://github.com/NixOS/nixpkgs/pull/415157 is merged.
  systemd.services.homepage-dashboard.environment.HOSTNAME = "::1";
}
