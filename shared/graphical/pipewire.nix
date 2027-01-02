{
  config,
  modules,
  ...
}:

let
  pw = config.programs.pipewire.package;
  wp = config.programs.wireplumber.package;
  svc = command: { type.service.command = command; };
in
{
  imports = with modules; [
    pipewire
    wireplumber
  ];

  # configure pipewire
  programs.pipewire = {
    enable = true;
    alsa.enable = true;
  };

  # configure wireplumber
  programs.wireplumber = {
    enable = true;
    settings = {
      # don't autoswitch to headset profile
      "wireplumber.settings"."bluetooth.autoswitch-to-headset-profile" = false;
    };
  };

  # start pipewire as a user service
  providers.services.users.vye.units = {
    pipewire = svc "${pw}/bin/pipewire";
    pipewire-pulse = svc "${pw}/bin/pipewire-pulse" // {
      requires = [ "wireplumber" ];
    };
    wireplumber = svc "${wp}/bin/wireplumber" // {
      requires = [ "pipewire" ];
    };
  };
}
