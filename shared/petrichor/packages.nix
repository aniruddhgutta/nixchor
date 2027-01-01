{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # niri
    awww
    waybar
    fuzzel
    mako
    swayidle
    swaylock

    # clipboard
    cliphist
    wl-clipboard

    # terminal
    foot
    wiremix
    bluetuith

    # script deps
    libnotify
    imagemagick
    playerctl
    wl-screenrec
    slurp
    pulseaudio

    # theming
    adwaita-icon-theme
    bibata-cursors
    adw-gtk3

    # media
    mpv-unwrapped
    mpd
    mpdris2-rs
    mpdscribble
    rmpc

    # default apps
    nautilus
    nwg-look
    swayimg
    (pkgs.zathura.override {
      plugins = [ pkgs.zathuraPkgs.zathura_pdf_poppler ];
    })
  ];

  # install font packages
  fonts.packages = with pkgs; [
    # defaults
    atkinson-hyperlegible-next
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji

    # monospace
    iosevka-slim
    nerd-fonts.symbols-only
  ];
}
