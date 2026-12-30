final: prev: {
  vimPlugins =
    prev.vimPlugins
    // {
      nvchad = prev.vimPlugins.nvchad.overrideAttrs {
        patches = [./nvchad/treesitter_autostart.patch];
      };
    };
}
