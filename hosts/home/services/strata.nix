{pkgs, strata, ...}: {
  imports = [strata.nixosModules.default];

  services.strata = {
    enable = true;
    package = pkgs.strata;
    family = "qwen4";
    model = "UD-Q4_K_XL";
  };
}
