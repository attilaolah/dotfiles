{config, ...}: let
  host = import ./host.nix;
in {
  networking = {
    hostName = host.name;
    search = [host.domain];
    firewall = {
      allowedTCPPorts = [22]; # SSH
      # Physical uplink onto the internal LAN (carries the default route).
      interfaces.enp7s0 = {
        allowedTCPPorts = [8096]; # Jellyfin
        allowedUDPPorts = [
          7359 # Jellyfin udP discovery announcements
          # Tailscale's tunnel port; without it inbound direct (non-DERP) tailnet connections are dropped here and
          # peers can only reach this host through a DERP relay.
          config.services.tailscale.port
        ];
      };
    };
    nftables.enable = true;

    networkmanager = {
      enable = true;
      # Disallow the ISP's DNS config.
      dns = "systemd-resolved";
    };
    # DNS with the hostname for certificate verification.
    nameservers = [
      "8.8.8.8#dns.google"
      "1.1.1.1#one.one.one.one"
    ];

    # FQDN used to override public addresses: home.dorn.haus should resolve to the Tailscale
    # IPs via flat A/AAAA records, but internally it is short-circuited to localhost.
    extraHosts = ''
      ::1 ${host.fqdn}
      127.0.0.2 ${host.fqdn}

      192.168.0.1 router
      192.168.1.1 uplink
    '';
  };
}
