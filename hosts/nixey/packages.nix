{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # cli
    usque
    android-tools

    # dev
    gnumake
    clang
    clang-tools

    # text editors
    kakoune
    kakoune-lsp
    kak-tree-sitter
    file
    fd
    neovim

    # creative
    ffmpeg-headless
    # gimp
    # obs-studio
    # davinci-resolve-studio

    # misc apps
    helium
    gnome-calculator
    aerc
    senpai
  ];
}
