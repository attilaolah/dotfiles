final: prev: let
  args = {
    cudaArch = builtins.replaceStrings ["."] [""] (builtins.head final.config.cudaCapabilities);
    pkgs = final // {cudaPackages_13_0 = final.cudaPackages;};
  };
in {
  strata-engine = prev.strata-engine.override args;
  strata-engine-q4-lite = prev.strata-engine-q4-lite.override args;
  strata-vision = prev.strata-vision.override args;

  strata = prev.strata.override {
    engine = final.strata-engine;
    engineQ4 = final.strata-engine-q4-lite;
    vision = final.strata-vision;
  };
  strata-serve = final.strata;
}
