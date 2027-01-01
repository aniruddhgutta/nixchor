inputs: with inputs; [
  (import ./trim-bibata.nix)
  (import ./nautilus-gstreamer.nix)
  (import ./sushi-heif.nix)
  (import ./cron-vim.nix)
  (import ./htop-vim.nix)
  (import ./iosevka-slim.nix)

  # adds packages from overlays to systemPackages
  nix-index-database.overlays.nix-index
  helium.overlays.default
  cedarlogic.overlays.default

  # replaces packages with custom forks
  davinci.overlays.default
  helix-fork.overlays.default
  pcmanfm.overlays.default
]
