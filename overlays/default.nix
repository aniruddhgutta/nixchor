inputs: with inputs; [
  (import ./trim-bibata.nix)
  (import ./trim-iosevka.nix)
  (import ./nautilus-gstreamer.nix)
  (import ./htop-vim.nix)
  (import ./intel-lpmd-arrowlake-h.nix)

  # adds packages from overlays to systemPackages
  nix-index-database.overlays.nix-index
  helium.overlays.default
  davinci.overlays.default
  photocraft.overlays.default
  cedarlogic.overlays.default

  # replaces helix with custom fork
  helix-fork.overlays.default

  # dropped:
  # (import ./sushi-heif.nix)        # time taking
  # chimerautils.overlays.default    # still not fledged out
  # finix-plymouth.overlays.default  # fairly useless
]
