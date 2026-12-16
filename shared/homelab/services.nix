{
  config,
  lib,
  pkgs,
  ...
}:

let
  duckdns = pkgs.writeShellScript "duckdns" ''
    read -r t < /etc/duckdns-token
    ${lib.getExe pkgs.curl} -fsS "https://www.duckdns.org/update?domains=vye&token=$t&ip="
  '';

  dim = pkgs.writeShellScript "screen-dim" ''
    for c in /sys/class/backlight/*; do
      echo 5 > "$c/brightness"
    done
  '';
in
{
  # update duckdns every 5 minutes
  providers.scheduler.tasks.duckdns = {
    interval = "5m";
    command = "${duckdns}";
  };

  # dim the screen on boot
  providers.services.units.screen-dim = {
    description = "dim screen";
    requires = config.providers.devices.lib.upTo "settled";
    type.oneshot.command = "${dim}";
  };
}
