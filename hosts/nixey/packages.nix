{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # cli
    android-tools

    # dev
    gnumake
    clang
    clang-tools

    # creative
    ffmpeg-headless
    obs-studio
    # davinci-resolve-studio
    photocraft

    # school
    cedarlogic
    simulide

    # misc apps
    helium
    gnome-calculator
    aerc
    senpai
  ];
}
