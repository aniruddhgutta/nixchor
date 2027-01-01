{
  # wires up configs required for petrichor
  imports = [
    ../graphical

    ./packages.nix
    ./services.nix
  ];

  # enable niri
  niri.enable = true;
}
