# https://github.com/NixOS/nixpkgs/issues/607735
final: prev:
if !prev.stdenv.hostPlatform.isDarwin
then {}
else {
  geos = prev.geos.override {inherit (final.llvmPackages_22) stdenv;};
}
