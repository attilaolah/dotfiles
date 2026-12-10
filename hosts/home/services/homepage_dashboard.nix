{
  services.homepage-dashboard = let
    title = "HOME";
    host = "home.dorn.haus";
    sections = {
      services = "Local Services";
      tailnet = "Tailnet Devices";
    };
  in {
    enable = true;
    listenPort = 43461; # port-for homepage
    # Default only allows localhost:8082; Caddy forwards the real Host header.
    allowedHosts = host;

    settings = {
      title = "${title} | ${host}";
      theme = "dark";
      blockStyle = "refined";
      layout = let
        style = "row";
      in {
        ${sections.services} = {
          inherit style;
          columns = 2;
        };
        ${sections.tailnet} = {
          style = "row";
          columns = 3;
        };
      };
    };

    services = [
      {
        ${sections.services} = [
          {
            Caddy = {
              icon = "caddy.svg";
              description = "Reverse proxy & TLS termination";
              href = "https://home.dorn.haus";
              widget = {
                type = "caddy";
                url = "http://127.0.0.1:2019";
              };
            };
          }
          {
            Jellyfin = {
              icon = "jellyfin.svg";
              description = "Media server";
              href = "https://jellyfin.home.dorn.haus";
              widget = {
                type = "jellyfin";
                url = "http://127.0.0.1:8096";
                key = "{{HOMEPAGE_FILE_JELLYFIN}}";
                version = 2;
                enableBlocks = true;
                enableMediaControl = false;
                enableNowPlaying = false;
              };
            };
          }
          {
            Strata = {
              href = "https://strata.home.dorn.haus/#monitor";
              icon = "https://strata.home.dorn.haus/web/favicon.svg";
              description = "LLM inference engine";
              widget = {
                type = "customapi";
                url = "http://[::1]:34490/health";
                display = "block";
                mappings = [
                  {
                    label = "Model";
                    field = "model";
                  }
                  {
                    label = "Context";
                    field = "max_context";
                    format = "number";
                  }
                ];
              };
            };
          }
          {
            Headroom = {
              href = "https://headroom.home.dorn.haus/dashboard";
              icon = "https://www.headroomlabs.ai/favicon.svg";
              description = "LLM context compression proxy";
              widget = {
                type = "customapi";
                url = "http://[::1]:10985/stats";
                display = "block";
                mappings = [
                  {
                    label = "Profile";
                    field = "config.savings_profile";
                  }
                  {
                    label = "Requests";
                    field = "summary.api_requests";
                  }
                  {
                    label = "Tokens saved";
                    field = "summary.compression.total_tokens_removed";
                    format = "number";
                  }
                  {
                    label = "Tokens saved";
                    field = "summary.compression.avg_compression_pct";
                    format = "percent";
                  }
                ];
              };
            };
          }
        ];
      }
      {
        ${sections.tailnet} =
          map
          ({
            name,
            id,
            hostname,
          }: {
            ${name} = {
              icon = "tailscale.svg";
              description = "Hostname: ${hostname}";
              href = "https://console.tailscale.com";
              widget = {
                type = "tailscale";
                deviceid = id;
                key = "{{HOMEPAGE_FILE_TAILSCALE}}";
              };
            };
          })
          [
            {
              name = "Workstation";
              id = "nsfQsJ8ytG11CNTRL";
              hostname = "home";
            }
            {
              name = "Laptop";
              id = "ndmhF9HChN11CNTRL";
              hostname = "work";
            }
            {
              name = "Phone";
              id = "nwtmoTbrwG11CNTRL";
              hostname = "pixel";
            }
          ];
      }
    ];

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

  systemd.services.homepage-dashboard = {
    environment = {
      # Bind to the IPv6 loopback only. Replace with
      # services.homepage-dashboard.listenAddress = "::1"; once
      # https://github.com/NixOS/nixpkgs/pull/415157 is merged.
      HOSTNAME = "::1";
      HOMEPAGE_FILE_JELLYFIN = "%d/jellyfin";
      HOMEPAGE_FILE_TAILSCALE = "%d/tailscale";
    };
    # Root-owned 0400 files, each containing only the corresponding API key.
    serviceConfig.LoadCredential = map (key: "${key}:/etc/homepage-dashboard/secrets/${key}.key") [
      "jellyfin"
      "tailscale"
    ];
  };
}
