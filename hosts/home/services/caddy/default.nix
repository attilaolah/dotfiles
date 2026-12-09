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
  systemd.services.caddy.unitConfig.ConditionPathExists = "/etc/caddy/cloudflare.key";

  # The key is root:tls and is not readable by the primary user.
  # Grant the dedicated Caddy service account access without relaxing that protection.
  users.groups.tls.members = lib.mkAfter ["caddy"];
}
