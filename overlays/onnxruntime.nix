# Remove once nixpkgs restores `removeReferencesTo` in onnxruntime's CUDA nativeBuildInputs:
# https://github.com/NixOS/nixpkgs/pull/608174
final: prev: {
  onnxruntime = final.lib.makeOverridable (
    args:
      (prev.onnxruntime.override args).overrideAttrs (old:
        final.lib.optionalAttrs (old.passthru.cudaSupport or false) {
          nativeBuildInputs = (old.nativeBuildInputs or []) ++ [final.removeReferencesTo];
        })
  ) {};
}
