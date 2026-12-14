{
  config,
  lib,
  pkgs,
  ...
}:

let
  vpn = pkgs.writeShellApplication {
    name = "usque-vpn";
    runtimeInputs = [
      config.programs.coreutils.package
      pkgs.usque
      pkgs.openresolv
    ];
    bashOptions = [ ];
    excludeShellChecks = [ "SC2046" ];
    text = ''
      IF=usque0

      # hook mode: usque re-runs this script after every (re)connect
      if [ -n "''${USQUE_EVENT:-}" ]; then
        ip route replace "''${USQUE_ENDPOINT%:*}" $(ip route show default | awk -v i="$IF" '$5!=i{print $2,$3,$4,$5;exit}')
        for f in 4 6; do ip -"$f" route replace default dev "$IF" metric 1; done
        echo 'nameserver 1.1.1.1' | resolvconf -x -m 0 -a "$IF"
        exit
      fi

      until ip route show default | grep -q .; do sleep 1; done

      mkdir -p /var/lib/usque
      cd /var/lib/usque || exit 1
      [ -s config.json ] || usque register -a || exit 1
      usque nativetun -n "$IF" --http2 --on-connect "$0" &
      trap 'kill $!' TERM INT
      wait
      resolvconf -d "$IF"
    '';
  };
in
{
  providers.services.units.usque = {
    description = "usque (cloudflare-warp masque)";
    type.service.command = lib.getExe vpn;
  };

  # use usque without a password
  providers.privileges.rules = map (a: {
    command = "initctl";
    args = [ a "usque" ];
    groups = [ "wheel" ];
    requirePassword = false;
  }) [ "start" "status" "stop" "reload" "restart" ];
}
