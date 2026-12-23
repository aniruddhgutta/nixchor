{
  modules,
  pkgs,
  ...
}:

{
  imports = [
    modules.cron

    ./containers.nix
    ./openssh.nix
    ./services.nix
  ];

  # enable cron
  services.cron = {
    enable = true;
    package = pkgs.cron;
  };

  # enable tailscale
  services.tailscale.enable = true;
}
