{
  description = "oceanicc's petrichor but nix-ified";

  inputs = {
    # nixpkgs (unstable)
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # nix-index database (for comma)
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # harmonix-related
    harmonix.url = "github:harmonix-community/harmonix";
    community-modules.url = "github:harmonix-community/community-modules";

    # chimerautils
    chimerautils = {
      url = "git+https://tangled.org/oceanicc.tngl.sh/chimerautils-nix?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # pcmanfm (fork)
    pcmanfm = {
      url = "git+https://tangled.org/oceanicc.tngl.sh/pcmanfm?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # helix (fork)
    helix-fork = {
      url = "git+https://tangled.org/oceanicc.tngl.sh/helix?ref=custom&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # helium (prebuilt)
    helium = {
      url = "git+https://tangled.org/oceanicc.tngl.sh/helium-nix?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # davinci-resolve-studio (prebuilt)
    davinci = {
      url = "git+https://tangled.org/oceanicc.tngl.sh/davinci-nix?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # cedarlogic (fork)
    cedarlogic = {
      url = "github:leviholliday/CedarLogic";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      harmonix,
      community-modules,
      ...
    }:
    # remove boilerplate
    let
      mkHost =
        {
          hostname,
          system ? "x86_64-linux",
          providers ? { },
          extraModules ? [ ],
        }:
        harmonix.lib.harmonixSystem {
          inherit (nixpkgs) lib;

          specialArgs = {
            inherit inputs;
            community = community-modules.nixosModules;

            # init + service manager
            providers = {
              services = "dinit";
              init = "self";
            }
            // providers;
          };

          modules = [
            {
              # configure nixpkgs
              nixpkgs.pkgs = import nixpkgs {
                inherit system;
                config.allowUnfree = true;
                overlays = import ./overlays inputs;
              };

              # hostname
              networking.hostName = hostname;
            }

            # default modules
            ./shared/base
            ./hosts/${hostname}
          ]
          ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        # laptop
        nixey = mkHost {
          hostname = "nixey";
          extraModules = [
            ./shared/petrichor
            ./shared/flatpak.nix
            ./shared/usque.nix
          ];
        };

        # homelab
        misato = mkHost {
          hostname = "misato";
          extraModules = [
            ./shared/homelab
          ];
        };

      };
    };

}
