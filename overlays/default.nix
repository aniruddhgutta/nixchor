inputs: [
  (import ./trim-bibata.nix)
  (import ./trim-iosevka.nix)
  (import ./nautilus-gstreamer.nix)
  # (import ./sushi-heif.nix)
  (import ./htop-vim.nix)
  (import ./intel-lpmd-arrowlake-h.nix)

  # adds pkgs.helium to systemPackages (from helium-nix)
  inputs.helium.overlays.default

  # replaces helix with custom fork (from helix-fork)
  inputs.helix-fork.overlays.default

  # adds pkgs.finix-plymouth to systemPackages (from finix-plymouth)
  inputs.finix-plymouth.overlays.default

  # adds davinci-resolve to systemPackages (from resolve)
  inputs.davinci.overlays.default

  # adds photocraft to systemPackages (from photocraft)
  inputs.photocraft.overlays.default

  # adds chimerautils
  # inputs.chimerautils.overlays.default
]
