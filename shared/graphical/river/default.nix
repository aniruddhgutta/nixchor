{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [ ./river-classic.nix ];

  options.river-classic.enable = lib.mkEnableOption "river-classic desktop";

  config = lib.mkIf config.river-classic.enable {
    # enable river-classic
    programs.river-classic.enable = true;

    # install xdg-portal-wlr
    xdg.portal = {
      portals = [ pkgs.xdg-desktop-portal-wlr ];
      config.river = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };
    };

    # install helper utilities
    environment.systemPackages = with pkgs; [
      (callPackage ../../../pkgs/dam/default.nix { })
      wl-clip-persist
      wlr-randr
      pcmanfm
    ];
  };
}
