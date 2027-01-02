{
  description = "NixOS flakes for attilaolah's personal computers.";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";
    flake-parts.url = "github:hercules-ci/flake-parts";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    mcp-nixos = {
      url = "github:utensils/mcp-nixos/v3.2.4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur-attilaolah = {
      url = "github:attilaolah/nur-packages";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    nur-xddxdd = {
      url = "github:xddxdd/nur-packages";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    programmer-dvorak-compose = {
      url = "github:attilaolah/programmer-dvorak-compose/v1.4.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # mcp-atlassian and its Python dependencies
    nixpkgs-patch-pr-567590-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/0ddcd3551ef4a0a8b15a5a33812f84edb937e686.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-2 = {
      url = "https://github.com/NixOS/nixpkgs/commit/173a72d5ae097ab2fa3093e39698167723516dc2.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-3 = {
      url = "https://github.com/NixOS/nixpkgs/commit/098773d83af20d256514af5c70430a3e9a14b7fe.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-4 = {
      url = "https://github.com/NixOS/nixpkgs/commit/620c978436c30207e9208ce2d38e6855fbd6f6fd.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-5 = {
      url = "https://github.com/NixOS/nixpkgs/commit/8e6fcb3334edf8ddfb9b09dcbec67d24d4dc44f9.patch?full_index=1";
      flake = false;
    };

    # python3Packages.qrcode: 8.2 -> 8.3.1
    nixpkgs-patch-pr-607676-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/edd8aae09a6eda4a3b9dab11f58bc9801e043517.patch?full_index=1";
      flake = false;
    };

    # gfxstream: fix build on Darwin
    nixpkgs-patch-pr-607718-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/4e7604256f346c5a5a8e9f95880cb50ddf7b5226.patch?full_index=1";
      flake = false;
    };

    # microsoft-gsl: 4.2.2 -> 5.0.1, fix build with clang
    nixpkgs-patch-pr-607742-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/192ad8b98397e398f57bd60a173f4da060544bf0.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-607742-2 = {
      url = "https://github.com/NixOS/nixpkgs/commit/43794b1e551d09c069b94d6cce4e80af0dbc63f5.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-607742-3 = {
      url = "https://github.com/NixOS/nixpkgs/commit/0d33ca43f4e1d07a4f9d4988bffa8bbed54cee5a.patch?full_index=1";
      flake = false;
    };

    # python3Packages.modal: 1.6.2 -> 1.7.1
    nixpkgs-patch-pr-607750 = {
      url = "https://github.com/NixOS/nixpkgs/commit/300fb7d880c24fe812c92f22243fc7a8da21eb17.patch?full_index=1";
      flake = false;
    };

    # python3Packages.fastmcp: disable broken test on Darwin
    nixpkgs-patch-pr-609804 = {
      url = "https://github.com/NixOS/nixpkgs/commit/1ecfaea2ac08f45409842e0ef978e79943bc255d.patch?full_index=1";
      flake = false;
    };

    # headroom: 0.46.0 -> 0.47.0
    nixpkgs-patch-pr-609985 = {
      url = "https://github.com/NixOS/nixpkgs/commit/ddf066fa5932ae9a2e2d16746b489857ee477219.patch?full_index=1";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-darwin,
    home-manager,
    flake-parts,
    # 3rd party overlays:
    llm-agents,
    mcp-nixos,
    nur-attilaolah,
    ...
  } @ inputs:
    flake-parts.lib.mkFlake {inherit inputs;} ({withSystem, ...}: let
      inherit (nixpkgs) lib;
      overlays =
        [
          nur-attilaolah.overlays.default
          llm-agents.overlays.shared-nixpkgs
          mcp-nixos.overlays.default
        ]
        ++ lib.mapAttrsToList
        (name: _: import (./overlays + "/${name}"))
        overlayFileNames;
      overlayFileNames =
        lib.filterAttrs
        (name: type: type == "regular" && lib.hasSuffix ".nix" name)
        (builtins.readDir ./overlays);
      unfree.allowUnfree = true;
    in {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        (import ./nixpkgs.nix {inherit inputs overlays unfree;})
        inputs.home-manager.flakeModules.home-manager
      ];

      flake = let
        hosts = {
          home = {
            system = "x86_64-linux";
            username = "ao";
            ncores = 20;
            nixpkgs.config = {
              cudaSupport = true;
              # To get the supported capabilities:
              # nvidia-smi --query-gpu=compute_cap --format=csv,noheader
              cudaCapabilities = ["8.6"]; # RTX 3070
              cudaForwardCompat = false;
            };
          };
          work = {
            hostname = "nb1635";
            system = "aarch64-darwin";
            username = "olaa";
            ncores = 10;
          };
        };

        platform = system: (import ./overlays/lib/platform.nix system).platform;
        platformHosts = p:
          lib.filterAttrs
          (_: value: (platform value.system) == p)
          hosts;
        specialArgs = {
          system,
          username,
          ncores,
          ...
        }:
          inputs
          // {
            inherit system ncores;
            user = {
              inherit username;
              fullname = "Attila Oláh";
            };
            platform = platform system;
          };

        mkConfigs = os: platform:
          lib.mapAttrs' (
            name: value: {
              name = value.hostname or name;
              value = withSystem value.system (_:
                inputs.nixpkgs-patcher.lib."${os}System" {
                  inherit (value) system;
                  modules = [
                    {
                      nixpkgs.config =
                        (value.nixpkgs.config or {})
                        // {
                          packageOverrides = pkgs: let
                            composed = lib.composeManyExtensions overlays;
                            final = pkgs // composed final pkgs;
                          in
                            composed final pkgs;
                        }
                        // unfree;
                    }
                    ./hosts/${name}/configuration.nix
                    (lib.optionalAttrs (os == "darwin") {
                      imports = [
                        inputs.programmer-dvorak-compose.darwinModules.default
                      ];
                    })
                    home-manager."${os}Modules".home-manager
                    ({pkgs, ...}: {
                      home-manager = {
                        backupFileExtension = "bkp";
                        extraSpecialArgs = specialArgs value // {inherit pkgs;};
                        sharedModules = [
                          inputs.sops-nix.homeManagerModules.sops
                        ];
                        users.${value.username} = import ./home_manager/home.nix;
                        useGlobalPkgs = true;
                        useUserPackages = true;
                      };
                    })
                  ];
                  specialArgs = specialArgs value;
                });
            }
          ) (platformHosts platform);
      in {
        nixosConfigurations = mkConfigs "nixos" "linux";
        darwinConfigurations = mkConfigs "darwin" "mac";

        # Expose the home-manager configurations directly.
        # This allows one to apply only the home-manager config without switching the system config by running:
        # home-manager switch --flake .#hostname (e.g. --flake .#home)
        homeConfigurations =
          lib.mapAttrs' (name: host: {
            name = host.hostname or name;
            value = withSystem host.system ({config, ...}: let
              pkgs = config._module.args.build (host.nixpkgs.config or {});
            in
              home-manager.lib.homeManagerConfiguration {
                inherit pkgs;
                modules = [
                  inputs.sops-nix.homeManagerModules.sops
                  ./home_manager/home.nix
                ];
                extraSpecialArgs = specialArgs host // {inherit pkgs;};
              });
          })
          hosts;
      };

      perSystem = {
        config,
        pkgs,
        system,
        ...
      }: {
        formatter = pkgs.alejandra;

        apps.port-for = {
          type = "app";
          program = lib.getExe (pkgs.writeShellApplication {
            name = "port-for";
            runtimeInputs = [pkgs.coreutils];
            text = ''
              if [ "$#" -ne 1 ]; then
                echo "Usage: port-for NAME" >&2
                exit 2
              fi
              hash=$(printf '%s' "$1" | sha256sum)
              hash="''${hash:0:4}"
              echo "$((1024 + 16#$hash % 64512))"
            '';
          });
        };

        packages = let
          packageNames = lib.unique (["opencode"]
            ++ lib.pipe (lib.attrNames overlayFileNames) [
              (map (name: lib.removeSuffix ".nix" name))
              (map (name: lib.replaceStrings ["_"] ["-"] name))
              (lib.filter (name: builtins.hasAttr name pkgs))
            ]);
          exportedPackages = lib.genAttrs packageNames (name: builtins.getAttr name pkgs);
          hashOutputsFor = name: let
            pkg = builtins.getAttr name pkgs;
            srcOutputs = lib.optionalAttrs (pkg ? passthru && pkg.passthru ? sources) (
              lib.mapAttrs'
              (system: source: lib.nameValuePair "${name}-src-${system}" source)
              pkg.passthru.sources
            );
          in
            srcOutputs
            // (lib.optionalAttrs (pkg ? src && lib.isDerivation pkg.src) {"${name}-src" = pkg.src;})
            // (lib.optionalAttrs (pkg ? cargoDeps) {"${name}-cargo-deps" = pkg.cargoDeps;})
            // (lib.optionalAttrs (pkg ? goModules) {"${name}-vendor" = pkg.goModules;})
            // (lib.optionalAttrs (pkg ? npmDeps) {"${name}-npm-deps" = pkg.npmDeps;});
          exportedHashOutputs = lib.foldl' lib.recursiveUpdate {} (map hashOutputsFor packageNames);
        in
          exportedPackages
          // exportedHashOutputs;

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            dix
            go-task
            pkgs.home-manager
            rom
            sops
          ];
        };
      };
    });
}
