{
  lib,
  pkgs,
  strata,
  ...
}: {
  imports = [strata.nixosModules.default];

  services.strata = {
    enable = true;
    package = pkgs.strata;
    family = "qwen4";
    model = "UD-Q4_K_XL";
    context = 256 * 1024;
  };

  systemd.services.strata.description = lib.mkForce "Strata: Qwen4-35B-A3B local inference engine";
}
