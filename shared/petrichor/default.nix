{ ... }:

{
  # wires up configs required for petrichor
  imports = [
    ./fonts.nix
    ./packages.nix
    ./services.nix

    ../nautilus.nix
    ../graphical/niri.nix
  ];
}
