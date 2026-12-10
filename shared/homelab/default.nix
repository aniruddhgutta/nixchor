{ ... }:

{
  imports = [
    ./containers.nix
    ./openssh.nix
    ./services.nix
  ];

  # TODO: check if needed
  # disable sleep when closed
  # services.logind.settings.Login.HandleLidSwitch = "ignore";

  # enable tailscale
  services.tailscale.enable = true;
}
