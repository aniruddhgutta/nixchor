inputs: [
  (import ./trim-bibata.nix)
  (import ./trim-iosevka.nix)
  (import ./nautilus-gstreamer.nix)
  (import ./htop-vim.nix)
  (import ./intel-lpmd-arrowlake-h.nix)

  # adds packages from overlays to systemPackages
  inputs.nix-index-database.overlays.nix-index
  inputs.helium.overlays.default
  inputs.finix-plymouth.overlays.default
  inputs.davinci.overlays.default
  inputs.photocraft.overlays.default

  # replaces helix with custom fork
  inputs.helix-fork.overlays.default

  # dropped:
  # (import ./sushi-heif.nix)             # time taking
  # inputs.chimerautils.overlays.default  # still not fledged out
]
