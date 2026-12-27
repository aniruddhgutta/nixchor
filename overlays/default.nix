inputs: with inputs; [
  (import ./trim-bibata.nix)
  (import ./nautilus-gstreamer.nix)
  (import ./sushi-heif.nix)
  (import ./cron-vim.nix)
  (import ./htop-vim.nix)
  (import ./iosevka-slim.nix)

  # adds packages from overlays to systemPackages
  nix-index-database.overlays.nix-index
  chimerautils.overlays.default
  helium.overlays.default
  davinci.overlays.default
  cedarlogic.overlays.default

  # replaces helix with custom fork
  helix-fork.overlays.default
]
