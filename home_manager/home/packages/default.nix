{
  config,
  lib,
  pkgs,
  llm-agents,
  ...
}: {
  home.packages = with pkgs;
    [
      # GNU tools.
      # Already part of NixOS, but explicitly listed so that Darwin systems would have them too.
      coreutils # cp, mv, rm, etc.
      findutils # find
      gawk # awk
      gnused # sed
      procps # watch
      util-linux # cal, etc.

      # CLI utilities:
      age
      alejandra
      any-nix-shell
      bat
      betterleaks
      bitbucket-cli
      btop
      cargo
      clang_22
      colordiff
      cue
      curl
      devenv
      difftastic
      dig
      dix
      exiftool
      expect
      fastfetch
      ffmpeg
      file
      gh
      gitleaks
      glow
      gnumake
      go-task
      go_latest
      gofumpt
      htop
      jira-cli-go
      jq
      killall
      kubectl
      kubernetes-helm
      libnotify
      mktemp
      nix-output-monitor
      nixpkgs-review
      openssl
      p7zip
      pciutils
      pinentry-tty
      prettier
      pv
      pwgen
      pyright
      rar
      rclone
      renovate
      ripgrep
      rom
      rsync
      ruff
      rustc
      shellcheck
      sops
      subversion
      termshark
      tmux
      tree
      ty
      unzip
      usbutils
      wget
      xkcdpass
      yaml-language-server
      yamllint
      yq-go
      zig
      zip
      zizmor

      # Virtualisation:
      crane
      podman
      podman-compose
      podman-tui
      skopeo

      # AI stuff:
      agent-deck
      bosun
      coderabbit
      ctx7
      headroom
      llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.hermes-agent
      qwen-code
      rea
      silverbullet

      # NodeJS
      bun
      deno
      nodejs_latest
      pnpm

      # GUI apps available on both Linux and Darwin.
      darktable
      google-chrome

      (catppuccin.override {
        variant = "mocha";
        accent = "mauve";
        themeList =
          [
            "bat"
            "btop"
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            "grub"
            "hyprland"
            "plymouth"
            "waybar"
          ];
      })
      (llama-cpp.override {
        cudaSupport = pkgs.config.cudaSupport or false;
        metalSupport = pkgs.stdenv.hostPlatform.isDarwin;
      })
      (import ./sops_restart.nix {inherit config lib pkgs;})

      # Python + packages.
      # Keep the latest Python version with commonly used packages.
      # Keep an extra list of packages used only for their binaries.
      python315
    ]
    ++ (with python315Packages; [
      pytest
      pyupgrade
    ])
    ++ (with python314Packages; [
      black
      huggingface-hub
      ipython
    ])
    ++ lib.lists.optionals pkgs.stdenv.hostPlatform.isLinux [
      # Not supported on darwin:
      bubblewrap
      traceroute

      # Using podman-compose on darwin instead.
      docker-compose

      # Theming:
      gsettings-desktop-schemas
      dconf-editor
      glib
      papirus-folders

      # Other GUI apps:
      discord
      foot
      gimp
      inkscape
      pavucontrol
      rawtherapee
      slack
      teams-for-linux
      wireshark

      # Gnome apps:
      cheese
      eog
      file-roller
      nautilus
    ];
}
