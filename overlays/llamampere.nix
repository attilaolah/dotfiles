final: prev: {
  llamaPackages = prev.llamaPackages.overrideScope (_: llamaPrev: {
    llama-cpp = llamaPrev.llama-cpp.overrideAttrs (old: {
      webui = old.webui.overrideAttrs (webuiOld: {
        # importNpmLock links this GitHub tarball as a file instead of unpacking it.
        installPhase = ''
          archive=$(readlink -f node_modules/llama-brand)
          rm node_modules/llama-brand
          mkdir node_modules/llama-brand
          tar -xzf "$archive" --strip-components=1 -C node_modules/llama-brand
          ${webuiOld.installPhase}
        '';
      });
    });
  });

  llama-cpp = final.llamaPackages.llama-cpp;
}
