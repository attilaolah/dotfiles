{
  services.tailscale = {
    enable = true;
    extraUpFlags = ["--accept-routes"];
    # Changes to the extra set flags require manual operator cutover.
    # This is intentional to allow a smooth, planned cutover when applying the config.
    extraSetFlags = ["--shields-up=false"];
  };
}
