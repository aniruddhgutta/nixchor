{ ... }:

{
  # wires up configs required for petrichor
  imports = [
    ./fonts.nix
    ./packages.nix
    ./services.nix

    ../filemanager.nix
    ../graphical/niri.nix
  ];
}
