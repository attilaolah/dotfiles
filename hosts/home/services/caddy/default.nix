{
  lib,
  pkgs,
  ...
}: {
  services.caddy = {
    enable = true;
    package = pkgs.caddy.withPlugins {
      plugins = ["github.com/caddy-dns/cloudflare@v0.2.4"];
      hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
    };

    extraConfig = builtins.readFile ./home.caddy;
  };

  # Allow HTTP, HTTPS and HTTP/3 on the tailnet without opening them globally.
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [80 443];
    allowedUDPPorts = [443];
  };

  # Provision /etc/caddy/cloudflare.key (caddy:caddy, 0400) with a dorn.haus
  # Cloudflare API token scoped to Zone / Zone / Read and Zone / DNS / Edit.
  # Token rotation requires a restart. The initial token expires on 2027-12-09.
  systemd.services.caddy = let
    key = "/etc/caddy/cloudflare.key";
  in {
    unitConfig.ConditionPathExists = key;
    # ExecReload also needs the path when it adapts the Caddyfile.
    environment.CADDY_CREDENTIALS_DIRECTORY = "%d";
    serviceConfig.LoadCredential = ["cloudflare:${key}"];
  };

  users.groups.tls.members = lib.mkAfter ["caddy"];
}
