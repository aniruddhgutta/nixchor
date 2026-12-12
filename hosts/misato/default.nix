{
  modules,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ]
  ++ (with modules; [
    dhcpcd
    earlyoom
    zram-swap
  ]);

  # enable microcode updates
  hardware.cpu.amd.updateMicrocode = true;

  # minimal stack
  stack = {
    devices = "mdevd";
    session = "none";
  };

  # enable various services
  services = {
    dhcpcd.enable = true;
    earlyoom.enable = true;
    zram-swap.enable = true;
  };
}
