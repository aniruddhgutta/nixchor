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

    # ginix-related
    finix.url = "github:harmonix-community/harmonix";
    community-modules.url = "github:harmonix-community/community-modules";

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

    # cedarlogic (fork)
    cedarlogic = {
      url = "github:leviholliday/CedarLogic";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
          stack ? { },
          init ? { },
          extraModules ? [ ],
        }:
        finix.lib.finixSystem {
          inherit (nixpkgs) lib;

          specialArgs = {
            inherit inputs;
            community = community-modules.nixosModules;

            # module selections; specialArgs (not options) so they can drive imports
            stack = {
              devices = "udev";
              session = "elogind";
            }
            // stack;
            init = {
              manager = "dinit";
              pid1 = "self";
            }
            // init;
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
          stack = {
            devices = "mdevd";
            session = "seatd";
          };
          extraModules = [
            ./shared/petrichor
            ./shared/flatpak.nix
            ./shared/usque.nix
          ];
        };

        # homelab
        misato = mkHost {
          hostname = "misato";
          stack = {
            devices = "mdevd";
            session = "none";
          };
          extraModules = [
            ./shared/homelab
          ];
        };

        # unused - plymouth, kakoune, gaming
      };
    };

}
