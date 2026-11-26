{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./intel.nix
    ./packages.nix
  ];

  # enable bluetooth
  services.bluetooth.enable = true;

  # enable cloudflare-warp via usque
  programs.resolvconf.settings.interface_order = lib.mkForce "lo lo[0-9] usque0";
  finit.services.usque = {
    description = "usque MASQUE VPN";
    runlevels = "2345";
    conditions = "net/route/default";
    command = "${pkgs.writeScript "usque-vpn" ''
      #!${pkgs.busybox}/bin/sh
      export PATH=${pkgs.busybox}/bin:${pkgs.usque}/bin:${pkgs.openresolv}/bin
      IF=usque0

      # hook mode: usque re-runs this script after every (re)connect
      if [ -n "$USQUE_EVENT" ]; then
        ip route replace ''${USQUE_ENDPOINT%:*} $(ip route show default | awk -v i=$IF '$5!=i{print $2,$3,$4,$5;exit}')
        for f in 4 6; do ip -$f route replace default dev $IF metric 1; done
        echo 'nameserver 1.1.1.1' | resolvconf -x -m 0 -a $IF
        exit
      fi

      mkdir -p /var/lib/usque && cd /var/lib/usque
      [ -s config.json ] || usque register -a || exit 1
      usque nativetun -n $IF --http2 --on-connect $0 &
      trap 'kill $!' TERM INT
      wait
      resolvconf -d $IF
    ''}";
  };

  # enable tailscale
  services.tailscale.enable = true;

  # disable services from starting on boot
  finit = {
    services.tailscaled.manual-start = lib.mkIf config.services.tailscale.enable true;
    services.bluetooth.manual-start = lib.mkIf config.services.bluetooth.enable true;
    tasks.tailscale-up.manual-start = lib.mkIf config.services.tailscale.enable true;
  };

  # change conservation mode passwordless
  environment.etc."doas.conf".text =
    "permit nopass :wheel cmd tee args /sys/bus/platform/devices/VPC2004:00/conservation_mode\n";

  # add windows entry to limine
  programs.limine.extraEntries = lib.mkIf (config.fileSystems ? "/media/windows") ''
    /Windows 11
      protocol: efi_boot_entry
      entry: Windows Boot Manager
  '';

  # enable plymouth
  programs.plymouth = {
    enable = true;
    theme = pkgs.finix-plymouth;
    font = "${pkgs.inter}/share/fonts/truetype/InterVariable.ttf";
  };
}
