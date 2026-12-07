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
  };

  systemd.services.strata.description = lib.mkForce "Strata: Qwen4-35B-A3B local inference engine";
}
