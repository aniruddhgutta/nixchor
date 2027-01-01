{
  config,
  modules,
  pkgs,
  ...
}:

{
  imports = [
    # desktops
    ./niri
    ./river

    # helpers
    ./pipewire.nix
    ./files.nix
  ] ++ (with modules; [
    seatd
    dconf
  ]);

  # enable seatd
  services.seatd.enable = true;
  users.users.vye.extraGroups = [ config.services.seatd.group "audio" "video" ];

  # install xdg-portal-gtk (bare minimum)
  xdg.portal = {
    enable = true;
    portals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # enable xdg icons and mime, install xdg-utils
  xdg = {
    icons.enable = true;
    mime.enable = true;
  };
  environment.systemPackages = [ pkgs.xdg-utils ];

  # enable dconf
  programs.dconf.enable = true;

  # enable fontconfig
  fonts.fontconfig.enable = true;
}
