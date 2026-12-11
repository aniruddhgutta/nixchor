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

    # finix-related
    finix.url = "github:finix-community/finix";
    community-modules.url = "github:aniruddhgutta/community-modules/intel-lpmd";

    # helix (fork)
    helix-fork = {
      url = "github:aniruddhgutta/helix/custom";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # helium (prebuilt)
    helium = {
      url = "github:aniruddhgutta/helium-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # davinci-resolve-studio (prebuilt)
    davinci = {
      url = "github:aniruddhgutta/davinci-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # photocraft (prebuilt)
    photocraft = {
      url = "github:nolight132/photocraft-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # cedarlogic (fork)
    cedarlogic = {
      url = "github:aniruddhgutta/CedarLogic";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # chimerautils (wip)
    # chimerautils = {
    #   url = "github:aniruddhgutta/chimerautils-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # macos inspired plymouth theme
    # finix-plymouth.url = "github:aniruddhgutta/finix-plymouth";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      finix,
      community-modules,
      ...
    }:
    # remove boilerplate
    let
      mkHost =
        {
          hostname,
          system ? "x86_64-linux",
          extraModules ? [ ],
        }:
        finix.lib.finixSystem {
          inherit (nixpkgs) lib;

          specialArgs = {
            inherit inputs;
            community = community-modules.nixosModules;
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

        # unused - plymouth, kakoune, gaming
      };
    };

}
