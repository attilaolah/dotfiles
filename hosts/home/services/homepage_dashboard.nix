{
  services.homepage-dashboard = let
    title = "DH8";
    host = "home.dorn.haus";
  in {
    enable = true;
    listenPort = 43461; # port-for homepage
    # Default only allows localhost:8082; Caddy forwards the real Host header.
    allowedHosts = host;

    settings = {
      theme = "dark";
      title = "${title} | ${host}";
    };

    widgets = [
      {
        greeting = {
          text = title;
          text_size = "2xl";
        };
      }
      {
        resources = {
          cpu = true;
          cputemp = true;
          memory = true;
          disk = "/";
          uptime = true;
          network = true;
        };
      }
    ];
  };

  # Bind to the IPv6 loopback only. Replace with
  # services.homepage-dashboard.listenAddress = "::1"; once
  # https://github.com/NixOS/nixpkgs/pull/415157 is merged.
  systemd.services.homepage-dashboard.environment.HOSTNAME = "::1";
}
