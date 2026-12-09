{
  services.tailscale = {
    enable = true;
    extraUpFlags = ["--accept-routes"];
    extraSetFlags = ["--shields-up=false"];
  };
}
