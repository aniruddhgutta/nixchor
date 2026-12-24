{
  modules,
  community,
  inputs,
  ...
}:

{
  imports = [
    modules.nix-daemon
    community.nh
  ];
  # note: no benefits to using lix as of now

  services.nix-daemon = {
    enable = true;

    # configure nix
    settings = {
      # try freeing space upto 5gb when only 1gb is free
      min-free = 1 * 1024 * 1024 * 1024;
      max-free = 5 * 1024 * 1024 * 1024;

      # aggressive gc
      keep-outputs = false;
      keep-derivations = false;
      auto-optimise-store = true;

      # enable flakes
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # enable cachix
      substituters = [
        "https://ginix.cachix.org"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "ginix.cachix.org-1:a3ZX0PmrMal5oRXP0U10n9h/Fvhdrz5pcpL6ApmX7Yg="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];

      # disable global registry
      flake-registry = "";

      # disable annoying git messages
      warn-dirty = false;

      # declutter home
      use-xdg-base-directories = true;
    };

  };

  # pin `nixpkgs#foo` to the locked input instead of the moving unstable ref
  environment.etc."nix/registry.json".text = builtins.toJSON {
    version = 2;
    flakes = [
      {
        from = {
          type = "indirect";
          id = "nixpkgs";
        };
        to = {
          type = "github";
          owner = "NixOS";
          repo = "nixpkgs";
          inherit (inputs.nixpkgs) rev narHash;
        };
      }
    ];
  };

  # enable nh
  programs.nh.enable = true;
}
