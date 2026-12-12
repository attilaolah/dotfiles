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
      url = "github:utensils/mcp-nixos/v3.1.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur-xddxdd = {
      url = "github:xddxdd/nur-packages";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    opencode = {
      url = "github:anomalyco/opencode/v2.5.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # rustingstrata: pure-Rust Strata engine, to try alongside strata.
    nur-ataraxiasjel = {
      url = "github:AtaraxiaSjel/nur";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    programmer-dvorak-compose = {
      url = "github:attilaolah/programmer-dvorak-compose/v1.4.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # mcp-atlassian: init at 0.24.8
    nixpkgs-patch-pr-567590-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/efa73e59d58727ce3837e6422c3dd8466cac0b17.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-2 = {
      url = "https://github.com/NixOS/nixpkgs/commit/23fa5cc4af3b0465a38fa2be45bd28d113ac6b4e.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-3 = {
      url = "https://github.com/NixOS/nixpkgs/commit/361f014286defcf104a09ae0b51343ff62c2be26.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-4 = {
      url = "https://github.com/NixOS/nixpkgs/commit/b8a39d278df9a33644eb8a47aef61f2d9ff6eeae.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-567590-5 = {
      url = "https://github.com/NixOS/nixpkgs/commit/c272a05ba83c93bf0c3e87c278d4f8cb62a19e73.patch?full_index=1";
      flake = false;
    };

    # codebase-memory-mcp: 0.12.1 -> 0.13.0
    nixpkgs-patch-pr-600153-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/bca976bcde0ac280fe455e5805380c7734979191.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-pr-600153-2 = {
      url = "https://github.com/NixOS/nixpkgs/commit/23084df1a39dc0dfde1734f94954c9ae9be53360.patch?full_index=1";
      flake = false;
    };

    # headroom: 0.44.0 -> 0.46.0
    nixpkgs-patch-pr-600301-1 = {
      url = "https://github.com/NixOS/nixpkgs/commit/8c323ea69ec49d88e8b8b4b176e5a8fad4110ca4.patch?full_index=1";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-darwin,
    home-manager,
    flake-parts,
    opencode,
    ...
  } @ inputs:
    flake-parts.lib.mkFlake {inherit inputs;} ({withSystem, ...}: let
      inherit (nixpkgs) lib;
      overlays =
        [
          opencode.overlays.default
          # Keep the upstream recursion workaround scoped to mcp-nixos until the fix is released:
          # https://github.com/utensils/mcp-nixos/commit/a0fb7ab7701d8aff179199536b7c2574ef05507a
          (final: prev:
            inputs.mcp-nixos.overlays.default
            (final
              // {
                python3Packages = final.python3Packages.overrideScope (_: pyPrev: {
                  mcp-types = pyPrev.mcp-types.overridePythonAttrs (_: {version = pyPrev.mcp.version;});
                });
              })
            prev)
          # Fix OpenCode build error:
          # Cannot find module '../../../script/native-arch' from '/build/source/packages/cli/script/build.ts'
          (final: prev: {opencode = prev.opencode.overrideAttrs (_: {src = opencode;});})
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
          // exportedHashOutputs
          // {
            # Not in the global overlays: the NUR repo re-imports pkgs.overlays,
            # so adding it there would recurse. Extend per use instead, like
            # strata.nix does with nur-xddxdd.
            rustingstrata = (pkgs.extend inputs.nur-ataraxiasjel.overlays.default).rustingstrata;
          };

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
