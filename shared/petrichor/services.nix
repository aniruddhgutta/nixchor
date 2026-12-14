{
  config,
  pkgs,
  ...
}:

# mirroring my dinit setup -
# https://codeberg.org/oceanicc/petrichor/src/branch/main/.config/dinit.d

let
  svc = command: { type.service.command = command; };
in
{
  providers.services.users.vye.units = {
    awww          = svc "${pkgs.awww}/bin/awww-daemon";
    awww-backdrop = svc "${pkgs.awww}/bin/awww-daemon --namespace backdrop";
    foot          = svc "${pkgs.foot}/bin/foot --server";
    mpd           = svc "${pkgs.mpd}/bin/mpd --no-daemon";
    swayidle      = svc "${pkgs.swayidle}/bin/swayidle";
    waybar        = svc "${pkgs.waybar}/bin/waybar";

    mpdris2-rs = svc "${pkgs.mpdris2-rs}/bin/mpdris2-rs" // {
      requires = [ "mpd" ];
    };
    mpdscribble = svc "${pkgs.mpdscribble}/bin/mpdscribble --no-daemon" // {
      requires = [ "mpd" ];
    };

    # volume osd
    mon-vol = svc "${config.users.users.vye.home}/.local/scripts/mon-vol" // {
      requires = [
        "pipewire-pulse"
        "wireplumber"
      ];
    };
  };
}
